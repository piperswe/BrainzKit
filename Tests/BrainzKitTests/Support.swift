import BrainzKit
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing

let sampleID = "5b11f4ce-a62d-471e-81fc-a69a8278c7da"

func fixture(_ name: String) throws -> Data {
    let url = try #require(Bundle.module.url(forResource: name, withExtension: "json", subdirectory: "Fixtures"))
    return try Data(contentsOf: url)
}

actor MockTransport: HTTPTransport {
    enum Step: Sendable {
        case response(String, Int = 200, [String: String] = [:])
        case data(Data, Int = 200, [String: String] = [:])
        case failure(URLError.Code)
    }
    private var steps: [Step]
    private(set) var requests: [URLRequest] = []
    private(set) var starts: [TimeInterval] = []
    init(_ steps: [Step]) { self.steps = steps }
    func send(_ request: URLRequest) async throws -> HTTPResponse {
        requests.append(request); starts.append(ProcessInfo.processInfo.systemUptime)
        guard !steps.isEmpty else { throw BrainzError.validation("Mock transport exhausted") }
        switch steps.removeFirst() {
        case .response(let json, let status, let headers): return .init(data: Data(json.utf8), metadata: .init(status: status, headers: headers))
        case .data(let data, let status, let headers): return .init(data: data, metadata: .init(status: status, headers: headers))
        case .failure(let code): throw URLError(code)
        }
    }
    func download(_ request: URLRequest) async throws -> HTTPDownload {
        let result = try await send(request)
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try result.data.write(to: file, options: .withoutOverwriting)
        return .init(file: file, metadata: result.metadata)
    }
}

actor AdvancingClock: BrainzClock {
    private var time: TimeInterval = 0
    private(set) var sleeps: [TimeInterval] = []
    func now() async -> TimeInterval { time }
    func sleep(for seconds: TimeInterval) async throws {
        try Task.checkCancellation(); sleeps.append(seconds); time += seconds
    }
}

func configuration(_ transport: any HTTPTransport, scheduler: RequestScheduler? = nil, interval: TimeInterval = 0, retries: Int = 0) throws -> ClientConfiguration {
    try .init(application: ApplicationIdentity(name: "BrainzKitTests", version: "1", contact: "https://example.test/contact"),
              baseURL: URL(string: "https://example.test/api")!, transport: transport,
              scheduler: scheduler ?? RequestScheduler(clock: AdvancingClock()), minimumRequestInterval: interval, maximumReadRetries: retries)
}

struct Clients: Sendable {
    let mb: MusicBrainzClient
    let cb: CritiqueBrainzClient
    let bb: BookBrainzClient
    let lb: ListenBrainzClient
    init(_ transport: any HTTPTransport) throws {
        let config = try configuration(transport)
        mb = try .init(configuration: config, accessToken: "test-token")
        cb = try .init(configuration: config, accessToken: "test-token")
        bb = try .init(configuration: config)
        lb = try .init(configuration: config, userToken: "test-token")
    }
}
