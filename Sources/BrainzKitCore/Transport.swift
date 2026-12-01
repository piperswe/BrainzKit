import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct HTTPResponse: Sendable {
    public let data: Data
    public let metadata: ResponseMetadata
    public init(data: Data, metadata: ResponseMetadata) { self.data = data; self.metadata = metadata }
}

/// Owns a temporary file. The consumer must move or remove it after use.
public struct HTTPDownload: Sendable {
    public let file: URL
    public let metadata: ResponseMetadata
    public init(file: URL, metadata: ResponseMetadata) { self.file = file; self.metadata = metadata }
}

public protocol HTTPTransport: Sendable {
    func send(_ request: URLRequest) async throws -> HTTPResponse
    func download(_ request: URLRequest) async throws -> HTTPDownload
}

/// The default fails explicitly instead of buffering potentially large archives in memory.
extension HTTPTransport {
    public func download(_ request: URLRequest) async throws -> HTTPDownload {
        throw BrainzError.validation("This transport does not support streaming file downloads.")
    }
}

public struct URLSessionTransport: HTTPTransport {
    private let session: URLSession
    public init(session: URLSession? = nil) {
        if let session { self.session = session }
        else {
            let config = URLSessionConfiguration.ephemeral
            config.httpShouldSetCookies = false
            config.urlCredentialStorage = nil
            self.session = URLSession(configuration: config)
        }
    }

    public func send(_ request: URLRequest) async throws -> HTTPResponse {
        let (data, response) = try await session.data(for: request, delegate: RedirectPolicy())
        return HTTPResponse(data: data, metadata: try metadata(response))
    }

    public func download(_ request: URLRequest) async throws -> HTTPDownload {
        let (file, response) = try await session.download(for: request, delegate: RedirectPolicy())
        return HTTPDownload(file: file, metadata: try metadata(response))
    }

    private func metadata(_ response: URLResponse) throws -> ResponseMetadata {
        guard let response = response as? HTTPURLResponse else { throw BrainzError.invalidResponse }
        var headers = [String: String]()
        for (key, value) in response.allHeaderFields { headers[String(describing: key)] = String(describing: value) }
        return .init(status: response.statusCode, headers: headers)
    }
}

private final class RedirectPolicy: NSObject, URLSessionTaskDelegate, Sendable {
    func urlSession(
        _ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest, completionHandler: @escaping @Sendable (URLRequest?) -> Void
    ) {
        guard let old = response.url, let new = request.url,
              !(old.scheme == "https" && new.scheme != "https") else { completionHandler(nil); return }
        var request = request
        if origin(old) != origin(new) { request.setValue(nil, forHTTPHeaderField: "Authorization") }
        completionHandler(request)
    }
}

/// Canonical origin, including effective port, for throttling and redirect credential isolation.
public func origin(_ url: URL) -> String {
    let scheme = url.scheme?.lowercased() ?? "https"
    let port = url.port ?? (scheme == "https" ? 443 : 80)
    return "\(scheme)://\(url.host?.lowercased() ?? ""):\(port)"
}

public protocol BrainzClock: Sendable {
    func now() async -> TimeInterval
    func sleep(for seconds: TimeInterval) async throws
}

public struct SystemBrainzClock: BrainzClock {
    public init() {}
    public func now() async -> TimeInterval { ProcessInfo.processInfo.systemUptime }
    public func sleep(for seconds: TimeInterval) async throws {
        // Sleep in bounded chunks to avoid UInt64 overflow on untrusted header values.
        var remaining = max(0, seconds)
        while remaining > 0 {
            let chunk = min(remaining, 60)
            try await Task.sleep(nanoseconds: UInt64(chunk * 1_000_000_000))
            remaining -= chunk
        }
        try Task.checkCancellation()
    }
}

/// Shared by all default clients in this process; custom clocks/schedulers enable deterministic tests.
public actor RequestScheduler {
    public static let shared = RequestScheduler()
    private let clock: any BrainzClock
    private var next = [String: TimeInterval]()
    public init(clock: any BrainzClock = SystemBrainzClock()) { self.clock = clock }

    public func acquire(origin: String, interval: TimeInterval) async throws {
        while true {
            try Task.checkCancellation()
            let now = await clock.now()
            let allowed = next[origin] ?? now
            if now >= allowed { next[origin] = now + interval; return }
            try await clock.sleep(for: allowed - now)
        }
    }

    public func deferRequests(origin: String, seconds: TimeInterval) async {
        guard seconds.isFinite, seconds > 0 else { return }
        let now = await clock.now()
        next[origin] = max(next[origin] ?? now, now + seconds)
    }
}

public struct ClientConfiguration: Sendable {
    public let application: ApplicationIdentity
    public let baseURL: URL
    public let transport: any HTTPTransport
    public let scheduler: RequestScheduler
    public let minimumRequestInterval: TimeInterval
    public let maximumReadRetries: Int
    public let timeout: TimeInterval

    public init(
        application: ApplicationIdentity, baseURL: URL,
        transport: any HTTPTransport = URLSessionTransport(), scheduler: RequestScheduler = .shared,
        minimumRequestInterval: TimeInterval = 1, maximumReadRetries: Int = 2, timeout: TimeInterval = 60
    ) throws {
        guard ["http", "https"].contains(baseURL.scheme?.lowercased()), baseURL.host != nil,
              baseURL.user == nil, baseURL.password == nil, baseURL.query == nil, baseURL.fragment == nil,
              minimumRequestInterval.isFinite, minimumRequestInterval >= 0,
              (0...2).contains(maximumReadRetries), timeout.isFinite, timeout > 0 else {
            throw BrainzError.validation("Invalid base URL, request interval, retry count, or timeout.")
        }
        self.application = application; self.baseURL = baseURL; self.transport = transport
        self.scheduler = scheduler; self.minimumRequestInterval = minimumRequestInterval
        self.maximumReadRetries = maximumReadRetries; self.timeout = timeout
    }
}

/// Internal service plumbing is public to allow separate package targets to share it.
/// Service clients expose only the operations appropriate for that service.
public struct BrainzHTTPClient: Sendable {
    public let configuration: ClientConfiguration
    private let token: String?
    private let authenticationScheme: String

    public init(configuration: ClientConfiguration, token: String? = nil, authenticationScheme: String = "Bearer") throws {
        if let token, token.isEmpty || token.contains(where: { $0.isWhitespace || $0.isNewline }) {
            throw BrainzError.validation("An access token must be nonempty and contain no whitespace.")
        }
        self.configuration = configuration; self.token = token; self.authenticationScheme = authenticationScheme
    }

    public func request(
        path: [String], query: [URLQueryItem] = [], method: String = "GET", body: Data? = nil,
        authenticated: Bool = false, accept: String = "application/json", trailingSlash: Bool = false
    ) throws -> URLRequest {
        if authenticated && token == nil { throw BrainzError.authenticationRequired }
        var url = configuration.baseURL
        for segment in path {
            guard !segment.isEmpty, segment != ".", segment != "..", !segment.contains("/") else {
                throw BrainzError.validation("Invalid URL path component.")
            }
            url.appendPathComponent(segment)
        }
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            throw BrainzError.validation("Invalid request URL.")
        }
        if trailingSlash && !components.path.hasSuffix("/") { components.path += "/" }
        if !query.isEmpty {
            components.queryItems = query
            // URLComponents permits literal '+', but form-style API query parsers treat it as a space.
            components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        }
        guard let finalURL = components.url else { throw BrainzError.validation("Invalid request URL.") }
        var request = URLRequest(url: finalURL, timeoutInterval: configuration.timeout)
        request.httpMethod = method; request.httpBody = body
        request.setValue(configuration.application.userAgent, forHTTPHeaderField: "User-Agent")
        request.setValue(accept, forHTTPHeaderField: "Accept")
        if body != nil { request.setValue("application/json", forHTTPHeaderField: "Content-Type") }
        if let token { request.setValue("\(authenticationScheme) \(token)", forHTTPHeaderField: "Authorization") }
        return request
    }

    public func get<Value: Decodable & Sendable>(
        _ type: Value.Type, path: [String], query: [URLQueryItem] = [], authenticated: Bool = false,
        trailingSlash: Bool = false
    ) async throws -> BrainzResponse<Value> {
        try await json(type, request: request(path: path, query: query, authenticated: authenticated, trailingSlash: trailingSlash))
    }

    public func json<Value: Decodable & Sendable>(
        _ type: Value.Type, request: URLRequest, safeToRetry: Bool = true
    ) async throws -> BrainzResponse<Value> {
        let result = try await execute(request, safeToRetry: safeToRetry)
        do {
            return .init(value: try JSONDecoder().decode(type, from: result.data), metadata: result.metadata)
        } catch { throw BrainzError.decoding(error) }
    }

    public func optionalJSON<Value: Decodable & Sendable>(
        _ type: Value.Type, request: URLRequest
    ) async throws -> BrainzResponse<Value?> {
        let result = try await execute(request)
        if result.metadata.status == 204 { return .init(value: nil, metadata: result.metadata) }
        do { return .init(value: try JSONDecoder().decode(type, from: result.data), metadata: result.metadata) }
        catch { throw BrainzError.decoding(error) }
    }

    public func binary(request: URLRequest) async throws -> BrainzResponse<BinaryPayload> {
        let result = try await execute(request)
        return .init(value: .init(data: result.data, mediaType: result.metadata.mediaType), metadata: result.metadata)
    }

    public func download(request: URLRequest, to destination: URL) async throws -> BrainzResponse<URL> {
        guard destination.isFileURL, !FileManager.default.fileExists(atPath: destination.path) else {
            throw BrainzError.validation("Download destination must be a new local file.")
        }
        var attempt = 0
        while true {
            try await acquire()
            let result: HTTPDownload
            do { result = try await configuration.transport.download(request) }
            catch {
                if try await retry(error, attempt: attempt, safe: true) { attempt += 1; continue }
                throw error
            }
            defer { try? FileManager.default.removeItem(at: result.file) }
            await applyCooldown(result.metadata)
            if !(200...299).contains(result.metadata.status) {
                if await retryStatus(result.metadata.status, attempt: attempt, safe: true) { attempt += 1; continue }
                throw BrainzError.api(status: result.metadata.status, message: nil, metadata: result.metadata)
            }
            guard result.metadata.mediaType == "application/zip" else { throw BrainzError.invalidResponse }
            try Task.checkCancellation()
            try FileManager.default.moveItem(at: result.file, to: destination)
            return .init(value: destination, metadata: result.metadata)
        }
    }

    public func execute(_ request: URLRequest, safeToRetry: Bool = true) async throws -> HTTPResponse {
        var attempt = 0
        while true {
            try await acquire()
            let result: HTTPResponse
            do { result = try await configuration.transport.send(request) }
            catch {
                if try await retry(error, attempt: attempt, safe: safeToRetry) { attempt += 1; continue }
                throw error
            }
            try Task.checkCancellation()
            await applyCooldown(result.metadata)
            if (200...299).contains(result.metadata.status) { return result }
            if await retryStatus(result.metadata.status, attempt: attempt, safe: safeToRetry) { attempt += 1; continue }
            throw BrainzError.api(status: result.metadata.status, message: message(result.data), metadata: result.metadata)
        }
    }

    private func acquire() async throws {
        try Task.checkCancellation()
        try await configuration.scheduler.acquire(origin: origin(configuration.baseURL), interval: configuration.minimumRequestInterval)
    }

    private func applyCooldown(_ metadata: ResponseMetadata) async {
        if let delay = metadata.rateLimit.cooldown(status: metadata.status) {
            await configuration.scheduler.deferRequests(origin: origin(configuration.baseURL), seconds: delay)
        }
    }

    private func retryStatus(_ status: Int, attempt: Int, safe: Bool) async -> Bool {
        guard safe, attempt < configuration.maximumReadRetries, [429, 502, 503, 504].contains(status) else { return false }
        await configuration.scheduler.deferRequests(origin: origin(configuration.baseURL), seconds: pow(2, Double(attempt)))
        return true
    }

    private func retry(_ error: any Error, attempt: Int, safe: Bool) async throws -> Bool {
        try Task.checkCancellation()
        guard safe, attempt < configuration.maximumReadRetries, let urlError = error as? URLError,
              [.timedOut, .cannotFindHost, .cannotConnectToHost, .networkConnectionLost, .dnsLookupFailed,
               .notConnectedToInternet, .resourceUnavailable].contains(urlError.code) else { return false }
        await configuration.scheduler.deferRequests(origin: origin(configuration.baseURL), seconds: pow(2, Double(attempt)))
        return true
    }

    private func message(_ data: Data) -> String? {
        guard let value = try? JSONDecoder().decode(JSONValue.self, from: data),
              case .string(var text) = value["error"] ?? value["message"] else { return nil }
        if let token { text = text.replacingOccurrences(of: token, with: "[redacted]") }
        return String(text.prefix(1024))
    }
}
