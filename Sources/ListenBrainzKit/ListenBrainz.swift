@_exported import BrainzKitCore
import Foundation

public enum ListenBrainz {
    public struct Envelope<Payload: Codable & Sendable>: Codable, Sendable {
        public var payload: Payload
        public init(payload: Payload) { self.payload = payload }
    }
    public enum ExportStatusTag: Sendable {}
    public typealias ExportStatus = OpenString<ExportStatusTag>
    public enum StatisticsRangeTag: Sendable {}
    public typealias StatisticsRange = OpenString<StatisticsRangeTag>
    public enum RadioMode: String, Sendable, Codable { case easy, medium, hard }
    public enum TagOperator: String, Sendable { case and = "AND", or = "OR" }
    public enum ExternalService: String, Sendable, CaseIterable { case spotify, appleMusic = "apple_music", soundcloud }
    public enum MetadataInclude: String, Sendable { case artist, tag, release, recording, releaseGroup = "release_group" }

    /// Some legacy recommendation responses encode seconds as a JSON string.
    public struct FlexibleTimestamp: Codable, Sendable, Equatable {
        public let seconds: Int64
        public init(seconds: Int64) { self.seconds = seconds }
        public init(from decoder: any Decoder) throws {
            let c = try decoder.singleValueContainer()
            if let n = try? c.decode(Int64.self) { seconds = n }
            else {
                let value = try c.decode(String.self)
                guard let n = Int64(value) else { throw DecodingError.dataCorruptedError(in: c, debugDescription: "Invalid epoch timestamp") }
                seconds = n
            }
        }
        public func encode(to encoder: any Encoder) throws { var c = encoder.singleValueContainer(); try c.encode(seconds) }
    }

    public struct ListenQuery: Sendable {
        public var count: Int?
        public var before: Int64?
        public var after: Int64?
        public init(count: Int? = nil, before: Int64? = nil, after: Int64? = nil) {
            self.count = count; self.before = before; self.after = after
        }
        func queryItems() throws -> [URLQueryItem] {
            guard before == nil || after == nil else { throw BrainzError.validation("Specify before or after, not both.") }
            if let count, !(1...1000).contains(count) { throw BrainzError.validation("Listen count must be between 1 and 1000.") }
            return queryItem("count", count.map(String.init)) + queryItem("max_ts", before.map(String.init)) + queryItem("min_ts", after.map(String.init))
        }
    }

    public struct CountPage: Sendable {
        public var count: Int
        public var offset: Int
        public init(count: Int = 25, offset: Int = 0) { self.count = count; self.offset = offset }
        func queryItems() throws -> [URLQueryItem] {
            guard (1...1000).contains(count), offset >= 0 else { throw BrainzError.validation("Invalid count or offset.") }
            return queryItem("count", String(count)) + queryItem("offset", String(offset))
        }
    }

    public struct StatisticsQuery: Sendable {
        public var range: StatisticsRange?
        public var page: CountPage?
        public init(range: StatisticsRange? = nil, page: CountPage? = nil) { self.range = range; self.page = page }
        func queryItems(paginated: Bool) throws -> [URLQueryItem] {
            guard paginated || page == nil else { throw BrainzError.validation("This statistics endpoint does not support pagination.") }
            return queryItem("range", range?.rawValue) + (try page?.queryItems() ?? [])
        }
    }

    public struct CompletedListen: Encodable, Sendable, Equatable {
        public var listenedAt: Int64
        public var trackMetadata: TrackMetadata
        public init(listenedAt: Int64, trackMetadata: TrackMetadata) { self.listenedAt = listenedAt; self.trackMetadata = trackMetadata }
        public init(listenedAt: Date, trackMetadata: TrackMetadata) throws {
            let seconds = listenedAt.timeIntervalSince1970.rounded(.down)
            guard seconds.isFinite, seconds >= Double(Int64.min), seconds < Double(Int64.max) else { throw BrainzError.validation("Invalid listen date.") }
            self.init(listenedAt: Int64(seconds), trackMetadata: trackMetadata)
        }
        enum CodingKeys: String, CodingKey { case listenedAt = "listened_at", trackMetadata = "track_metadata" }
    }

    public struct PlayingNow: Encodable, Sendable, Equatable {
        public var trackMetadata: TrackMetadata
        public init(trackMetadata: TrackMetadata) { self.trackMetadata = trackMetadata }
        enum CodingKeys: String, CodingKey { case trackMetadata = "track_metadata" }
    }

    public struct RecordingLookup: Codable, Sendable {
        public var artistName: String
        public var recordingName: String
        public var releaseName: String?
        public init(artistName: String, recordingName: String, releaseName: String? = nil) {
            self.artistName = artistName; self.recordingName = recordingName; self.releaseName = releaseName
        }
        enum CodingKeys: String, CodingKey { case artistName = "artist_name", recordingName = "recording_name", releaseName = "release_name" }
        func validate() throws {
            guard !artistName.isEmpty, !recordingName.isEmpty,
                  artistName.unicodeScalars.count + recordingName.unicodeScalars.count + (releaseName?.unicodeScalars.count ?? 0) <= 250 else {
                throw BrainzError.validation("Recording lookup requires artist and recording names totaling at most 250 characters with the release name.")
            }
        }
    }
}
extension ListenBrainz.Envelope: Equatable where Payload: Equatable {}
extension OpenString where Tag == ListenBrainz.ExportStatusTag {
    public static var waiting: Self { "waiting" }
    public static var inProgress: Self { "in_progress" }
    public static var completed: Self { "completed" }
    public static var failed: Self { "failed" }
}
extension OpenString where Tag == ListenBrainz.StatisticsRangeTag {
    public static var allTime: Self { "all_time" }
    public static var week: Self { "week" }
    public static var month: Self { "month" }
    public static var quarter: Self { "quarter" }
    public static var halfYearly: Self { "half_yearly" }
    public static var year: Self { "year" }
    public static var thisWeek: Self { "this_week" }
    public static var thisMonth: Self { "this_month" }
    public static var thisYear: Self { "this_year" }
}

public struct ListenBrainzClient: Sendable {
    let http: BrainzHTTPClient
    public init(configuration: ClientConfiguration, userToken: String? = nil) throws {
        http = try BrainzHTTPClient(configuration: configuration, token: userToken, authenticationScheme: "Token")
    }
    /// Base URL is the origin, without /1, because player endpoints are not version-prefixed.
    public init(application: ApplicationIdentity, userToken: String? = nil, baseURL: URL = URL(string: "https://api.listenbrainz.org")!) throws {
        try self.init(configuration: ClientConfiguration(application: application, baseURL: baseURL), userToken: userToken)
    }
    func get<T: Decodable & Sendable>(_ type: T.Type, _ path: [String], query: [URLQueryItem] = [], auth: Bool = false, slash: Bool = false) async throws -> BrainzResponse<T> {
        try await http.get(type, path: ["1"] + path, query: query, authenticated: auth, trailingSlash: slash)
    }
    func post<T: Decodable & Sendable, Body: Encodable>(_ type: T.Type, _ path: [String], body: Body, auth: Bool = false, slash: Bool = false) async throws -> BrainzResponse<T> {
        try await http.json(type, request: http.request(path: ["1"] + path, method: "POST", body: JSONEncoder().encode(body), authenticated: auth, trailingSlash: slash))
    }
    func validateIDs(_ ids: [String], maximum: Int = 1000) throws {
        guard (1...maximum).contains(ids.count) else { throw BrainzError.validation("Expected between 1 and \(maximum) identifiers.") }
        try ids.forEach(validateUUID)
    }
}
