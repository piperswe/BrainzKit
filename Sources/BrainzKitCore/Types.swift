import Foundation

/// JSON used only for open-ended metadata, extension dictionaries, and heterogeneous values.
public enum JSONValue: Codable, Sendable, Equatable {
    case null, bool(Bool), integer(Int64), number(Double), string(String)
    case array([JSONValue]), object([String: JSONValue])

    public init(from decoder: any Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .null }
        else if let v = try? c.decode(Bool.self) { self = .bool(v) }
        else if let v = try? c.decode(Int64.self) { self = .integer(v) }
        else if let v = try? c.decode(Double.self) { self = .number(v) }
        else if let v = try? c.decode(String.self) { self = .string(v) }
        else if let v = try? c.decode([JSONValue].self) { self = .array(v) }
        else { self = .object(try c.decode([String: JSONValue].self)) }
    }

    public func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .null: try c.encodeNil()
        case .bool(let v): try c.encode(v)
        case .integer(let v): try c.encode(v)
        case .number(let v): try c.encode(v)
        case .string(let v): try c.encode(v)
        case .array(let v): try c.encode(v)
        case .object(let v): try c.encode(v)
        }
    }

    public subscript(key: String) -> JSONValue? {
        guard case .object(let value) = self else { return nil }
        return value[key]
    }
}

/// An open vocabulary. Unknown upstream values are retained rather than failing decoding.
public struct OpenString<Tag: Sendable>: RawRepresentable, Codable, Sendable, Hashable,
    ExpressibleByStringLiteral, CustomStringConvertible
{
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(stringLiteral value: String) { rawValue = value }
    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }
    public func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer(); try c.encode(rawValue)
    }
    public var description: String { rawValue }
}

/// A date whose precision can be year, month, or day. Retains the upstream spelling.
public struct PartialDate: RawRepresentable, Codable, Sendable, Hashable, CustomStringConvertible {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }
    public func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer(); try c.encode(rawValue)
    }
    public var year: Int? { rawValue.split(separator: "-").first.flatMap { Int($0) } }
    public var month: Int? { components.count > 1 ? Int(components[1]) : nil }
    public var day: Int? { components.count > 2 ? Int(components[2]) : nil }
    public var description: String { rawValue }
    private var components: [Substring] { rawValue.split(separator: "-", omittingEmptySubsequences: false) }
}

/// CritiqueBrainz uses RFC 1123 timestamps; keeping the source avoids precision loss.
public struct HTTPDate: RawRepresentable, Codable, Sendable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }
    public func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer(); try c.encode(rawValue)
    }
    public var date: Date? { Self.parse(rawValue) }
    public static func parse(_ value: String) -> Date? {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "EEE, dd MMM yyyy HH:mm:ss zzz"
        return f.date(from: value)
    }
}

public struct ISO8601Timestamp: RawRepresentable, Codable, Sendable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(from decoder: any Decoder) throws { rawValue = try decoder.singleValueContainer().decode(String.self) }
    public func encode(to encoder: any Encoder) throws { var c = encoder.singleValueContainer(); try c.encode(rawValue) }
    public var date: Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: rawValue) ?? ISO8601DateFormatter().date(from: rawValue)
    }
}

public struct ApplicationIdentity: Sendable, Equatable {
    public let name: String
    public let version: String
    public let contact: String
    public init(name: String, version: String, contact: String) throws {
        guard !name.isEmpty, !version.isEmpty, !contact.isEmpty,
              !name.contains(where: { $0.isWhitespace || $0 == "/" }),
              !version.contains(where: { $0.isWhitespace }),
              !contact.contains("\r"), !contact.contains("\n"),
              !name.contains("\r"), !version.contains("\n") else {
            throw BrainzError.validation("Application name, version, and contact must form a valid User-Agent.")
        }
        self.name = name; self.version = version; self.contact = contact
    }
    public var userAgent: String { "\(name)/\(version) (\(contact))" }
}

public struct RateLimit: Sendable, Equatable {
    public let limit: Int?
    public let remaining: Int?
    public let resetIn: TimeInterval?
    public let resetAt: Date?
    public let retryAfter: TimeInterval?

    public init(headers: [String: String], now: Date = Date()) {
        let h = headers.reduce(into: [String: String]()) { $0[$1.key.lowercased()] = $1.value }
        limit = h["x-ratelimit-limit"].flatMap(Int.init)
        remaining = h["x-ratelimit-remaining"].flatMap(Int.init)
        resetIn = h["x-ratelimit-reset-in"].flatMap(Double.init).flatMap { $0.isFinite ? max(0, $0) : nil }
        resetAt = h["x-ratelimit-reset"].flatMap(Double.init).flatMap { $0.isFinite ? Date(timeIntervalSince1970: $0) : nil }
        retryAfter = h["retry-after"].flatMap { value in
            if let seconds = Double(value), seconds.isFinite { return max(0, seconds) }
            return HTTPDate.parse(value).map { max(0, $0.timeIntervalSince(now)) }
        }
    }

    public func cooldown(status: Int, now: Date = Date()) -> TimeInterval? {
        var delays = [TimeInterval]()
        if let retryAfter { delays.append(retryAfter) }
        if remaining == 0 || status == 429 {
            if let resetIn { delays.append(resetIn) }
            else if let resetAt { delays.append(max(0, resetAt.timeIntervalSince(now))) }
        }
        return delays.max()
    }
}

public struct ResponseMetadata: Sendable, Equatable {
    public let status: Int
    /// Lowercase HTTP field names.
    public let headers: [String: String]
    public init(status: Int, headers: [String: String] = [:]) {
        self.status = status
        self.headers = headers.reduce(into: [:]) { $0[$1.key.lowercased()] = $1.value }
    }
    public var rateLimit: RateLimit { RateLimit(headers: headers) }
    public var mediaType: String? { headers["content-type"]?.split(separator: ";").first.map { $0.trimmingCharacters(in: .whitespaces).lowercased() } }
}

public struct BrainzResponse<Value: Sendable>: Sendable {
    public let value: Value
    public let metadata: ResponseMetadata
    public init(value: Value, metadata: ResponseMetadata) { self.value = value; self.metadata = metadata }
}
extension BrainzResponse: Equatable where Value: Equatable {}

public struct BinaryPayload: Sendable, Equatable {
    public let data: Data
    public let mediaType: String?
    public init(data: Data, mediaType: String?) { self.data = data; self.mediaType = mediaType }
}

public struct EmptyResponse: Codable, Sendable, Equatable { public init() {} }

public enum BrainzError: Error, Sendable, CustomStringConvertible {
    case validation(String)
    case authenticationRequired
    case invalidResponse
    /// The server message is redacted. No request headers or bodies are retained.
    case api(status: Int, message: String?, metadata: ResponseMetadata)
    /// The underlying DecodingError remains available for its coding path.
    case decoding(any Error)

    public var description: String {
        switch self {
        case .validation(let message): return message
        case .authenticationRequired: return "This operation requires a caller-supplied token."
        case .invalidResponse: return "The server did not return the expected HTTP response."
        case .api(let status, let message, _): return "HTTP \(status)" + (message.map { ": \($0)" } ?? "")
        case .decoding: return "The server response could not be decoded."
        }
    }
}

public struct PageRequest: Sendable, Equatable {
    public let limit: Int
    public let offset: Int
    public init(limit: Int = 25, offset: Int = 0) throws {
        guard limit >= 0, offset >= 0 else { throw BrainzError.validation("Pagination values cannot be negative.") }
        self.limit = limit; self.offset = offset
    }
    public func validate(maximum: Int, minimum: Int = 1) throws {
        guard (minimum...maximum).contains(limit) else {
            throw BrainzError.validation("Page limit must be between \(minimum) and \(maximum).")
        }
    }
    public var queryItems: [URLQueryItem] {
        [.init(name: "limit", value: String(limit)), .init(name: "offset", value: String(offset))]
    }
}

public func queryItem(_ name: String, _ value: String?) -> [URLQueryItem] {
    value.map { [.init(name: name, value: $0)] } ?? []
}

public func validateUUID(_ value: String) throws {
    guard UUID(uuidString: value) != nil else { throw BrainzError.validation("Expected a UUID identifier.") }
}
