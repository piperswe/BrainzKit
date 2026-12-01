@_exported import BrainzKitCore
import Foundation

public enum MusicBrainz {}

public protocol MusicBrainzResource: Codable, Sendable {
    static var resource: String { get }
    static var listKey: String { get }
}
extension MusicBrainzResource {
    public static var listKey: String { resource == "series" ? "series" : resource + "s" }
}

extension MusicBrainz {
    /// Disc lookup can return a known disc, a CD stub, or fuzzy-matched releases.
    public enum DiscLookup: Decodable, Sendable {
        case disc(Disc), cdStub(CDStub), releases(Page<Release>)
        private enum Keys: String, CodingKey { case id, tracks, releases }
        public init(from decoder: any Decoder) throws {
            let c = try decoder.container(keyedBy: Keys.self)
            if c.contains(.tracks) { self = .cdStub(try CDStub(from: decoder)) }
            else if c.contains(.id) { self = .disc(try Disc(from: decoder)) }
            else { self = .releases(try Page<Release>(from: decoder)) }
        }
    }

    /// A page retains the server's count and offset. Includes nested in lookups can be truncated.
    public struct Page<Item: MusicBrainzResource>: Decodable, Sendable {
        public let items: [Item]
        public let count: Int
        public let offset: Int
        public let created: String?
        public init(from decoder: any Decoder) throws {
            let c = try decoder.container(keyedBy: Key.self)
            items = try c.decode([Item].self, forKey: Key(Item.listKey))
            count = try c.decodeIfPresent(Int.self, forKey: Key("count"))
                ?? c.decodeIfPresent(Int.self, forKey: Key(Item.resource + "-count")) ?? items.count
            offset = try c.decodeIfPresent(Int.self, forKey: Key("offset"))
                ?? c.decodeIfPresent(Int.self, forKey: Key(Item.resource + "-offset")) ?? 0
            created = try c.decodeIfPresent(String.self, forKey: Key("created"))
        }
        private struct Key: CodingKey {
            let stringValue: String
            var intValue: Int? { nil }
            init(_ value: String) { stringValue = value }
            init?(stringValue: String) { self.init(stringValue) }
            init?(intValue: Int) { return nil }
        }
    }

    public struct Include: RawRepresentable, Sendable, Hashable, ExpressibleByStringLiteral {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(stringLiteral value: String) { rawValue = value }
        public static let aliases: Self = "aliases"
        public static let annotation: Self = "annotation"
        public static let artistCredits: Self = "artist-credits"
        public static let recordings: Self = "recordings"
        public static let releases: Self = "releases"
        public static let releaseGroups: Self = "release-groups"
        public static let works: Self = "works"
        public static let labels: Self = "labels"
        public static let media: Self = "media"
        public static let discIDs: Self = "discids"
        public static let isrcs: Self = "isrcs"
        public static let tags: Self = "tags"
        public static let genres: Self = "genres"
        public static let ratings: Self = "ratings"
        public static let userTags: Self = "user-tags"
        public static let userGenres: Self = "user-genres"
        public static let userRatings: Self = "user-ratings"
        public static let userCollections: Self = "user-collections"
        public static func relationships(to entity: Entity) -> Self { .init(rawValue: entity.rawValue + "-rels") }
    }

    public enum Entity: String, Sendable, CaseIterable {
        case area, artist, collection, event, genre, instrument, label, place, recording, release
        case releaseGroup = "release-group", series, work, url
    }

    public struct Options: Sendable {
        public var includes: Set<Include>
        public var types: [String]
        public var statuses: [String]
        public var releaseGroupStatus: String?
        public init(includes: Set<Include> = [], types: [String] = [], statuses: [String] = [], releaseGroupStatus: String? = nil) {
            self.includes = includes; self.types = types; self.statuses = statuses
            self.releaseGroupStatus = releaseGroupStatus
        }
        var authenticated: Bool { includes.contains { $0.rawValue.hasPrefix("user-") } }
        var query: [URLQueryItem] {
            (includes.isEmpty ? [] : [.init(name: "inc", value: includes.map(\.rawValue).sorted().joined(separator: "+"))])
                + (types.isEmpty ? [] : [.init(name: "type", value: types.joined(separator: "|"))])
                + (statuses.isEmpty ? [] : [.init(name: "status", value: statuses.joined(separator: "|"))])
                + queryItem("release-group-status", releaseGroupStatus)
        }
    }

    public struct BrowseSource: Sendable {
        public let parameter: String
        public let value: String
        public init(_ entity: Entity, id: String) throws {
            try validateUUID(id); parameter = entity.rawValue; value = id
        }
        public static func editor(_ name: String) throws -> Self {
            guard !name.isEmpty else { throw BrainzError.validation("Editor name cannot be empty.") }
            return .init(parameter: "editor", value: name)
        }
        public static func track(_ id: String) throws -> Self {
            try validateUUID(id); return .init(parameter: "track", value: id)
        }
        public static func trackArtist(_ id: String) throws -> Self {
            try validateUUID(id); return .init(parameter: "track_artist", value: id)
        }
        private init(parameter: String, value: String) { self.parameter = parameter; self.value = value }
    }
}

public struct MusicBrainzClient: Sendable {
    private let http: BrainzHTTPClient
    public init(configuration: ClientConfiguration, accessToken: String? = nil) throws {
        http = try BrainzHTTPClient(configuration: configuration, token: accessToken)
    }
    public init(application: ApplicationIdentity, accessToken: String? = nil, baseURL: URL = URL(string: "https://musicbrainz.org/ws/2")!) throws {
        try self.init(configuration: ClientConfiguration(application: application, baseURL: baseURL), accessToken: accessToken)
    }

    public func lookup<Item: MusicBrainzResource>(
        _ type: Item.Type, id: String, options: MusicBrainz.Options = .init()
    ) async throws -> BrainzResponse<Item> {
        try validateUUID(id)
        guard MusicBrainz.Entity(rawValue: Item.resource) != nil else { throw BrainzError.validation("This resource does not support MBID lookup.") }
        return try await http.get(type, path: [Item.resource, id], query: jsonQuery + options.query, authenticated: options.authenticated)
    }

    public func search<Item: MusicBrainzResource>(
        _ type: Item.Type, query: String, page: PageRequest? = nil, dismax: Bool = false
    ) async throws -> BrainzResponse<MusicBrainz.Page<Item>> {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !["genre", "collection", "url"].contains(Item.resource) else {
            throw BrainzError.validation("A nonempty query and a searchable resource are required.")
        }
        if let page { try page.validate(maximum: 100) }
        return try await http.get(MusicBrainz.Page<Item>.self, path: [Item.resource], query:
            jsonQuery + [.init(name: "query", value: query), .init(name: "dismax", value: dismax ? "true" : "false")]
            + (page?.queryItems ?? []))
    }

    public func browse<Item: MusicBrainzResource>(
        _ type: Item.Type, by source: MusicBrainz.BrowseSource, page: PageRequest? = nil,
        options: MusicBrainz.Options = .init()
    ) async throws -> BrainzResponse<MusicBrainz.Page<Item>> {
        let allowed: [String: Set<String>] = [
            "area": ["collection"], "artist": ["area", "collection", "recording", "release", "release-group", "work"],
            "collection": ["area", "artist", "editor", "event", "label", "place", "recording", "release", "release-group", "work"],
            "event": ["area", "artist", "collection", "event", "place"], "genre": ["collection"], "instrument": ["collection"],
            "label": ["area", "collection", "release"], "place": ["area", "collection"],
            "recording": ["artist", "collection", "release", "work"],
            "release": ["area", "artist", "collection", "label", "track", "track_artist", "recording", "release-group"],
            "release-group": ["artist", "collection", "release"], "series": ["collection"], "work": ["artist", "collection"],
        ]
        guard allowed[Item.resource]?.contains(source.parameter) == true else {
            throw BrainzError.validation("Unsupported browse resource/source combination.")
        }
        if let page { try page.validate(maximum: 100) }
        return try await http.get(MusicBrainz.Page<Item>.self, path: [Item.resource], query:
            jsonQuery + [.init(name: source.parameter, value: source.value)] + (page?.queryItems ?? []) + options.query,
            authenticated: options.authenticated)
    }

    public func allGenres(page: PageRequest? = nil) async throws -> BrainzResponse<MusicBrainz.Page<MusicBrainz.Genre>> {
        if let page { try page.validate(maximum: 100) }
        return try await http.get(MusicBrainz.Page<MusicBrainz.Genre>.self, path: ["genre", "all"], query: jsonQuery + (page?.queryItems ?? []))
    }

    public func allGenreNames() async throws -> BrainzResponse<String> {
        let result = try await http.execute(http.request(path: ["genre", "all"], query: [.init(name: "fmt", value: "txt")], accept: "text/plain"))
        guard let text = String(data: result.data, encoding: .utf8) else { throw BrainzError.invalidResponse }
        return .init(value: text, metadata: result.metadata)
    }

    public func disc(id: String, tableOfContents: [Int]? = nil, excludeCDStubs: Bool = false, mediaFormats: [String] = [], options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.DiscLookup> {
        var query = jsonQuery + options.query
        if let tableOfContents { query += queryItem("toc", tableOfContents.map(String.init).joined(separator: " ")) }
        if excludeCDStubs { query += queryItem("cdstubs", "no") }
        if !mediaFormats.isEmpty { query += queryItem("media-format", mediaFormats.joined(separator: "|")) }
        return try await http.get(MusicBrainz.DiscLookup.self, path: ["discid", id], query: query, authenticated: options.authenticated)
    }

    public func recordings(isrc: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.ISRCResult> {
        try await http.get(MusicBrainz.ISRCResult.self, path: ["isrc", isrc], query: jsonQuery + options.query, authenticated: options.authenticated)
    }
    public func works(iswc: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.ISWCResult> {
        try await http.get(MusicBrainz.ISWCResult.self, path: ["iswc", iswc], query: jsonQuery + options.query, authenticated: options.authenticated)
    }
    public func url(resource: String, options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.URLResource> {
        try await http.get(MusicBrainz.URLResource.self, path: ["url"], query: jsonQuery + queryItem("resource", resource) + options.query)
    }
    public func urls(resources: [String], options: MusicBrainz.Options = .init()) async throws -> BrainzResponse<MusicBrainz.URLResults> {
        guard (2...100).contains(resources.count) else { throw BrainzError.validation("Batch URL lookup requires 2 to 100 resources.") }
        return try await http.get(MusicBrainz.URLResults.self, path: ["url"], query:
            jsonQuery + resources.map { .init(name: "resource", value: $0) } + options.query)
    }
    public func collection(id: String, contents: MusicBrainz.Entity) async throws -> BrainzResponse<MusicBrainz.Collection> {
        try validateUUID(id)
        guard contents != .collection, contents != .url else { throw BrainzError.validation("Unsupported collection contents.") }
        let plural = contents == .series ? "series" : contents.rawValue + "s"
        return try await http.get(MusicBrainz.Collection.self, path: ["collection", id, plural], query: jsonQuery)
    }
    public func userTags(entity: MusicBrainz.Entity, id: String) async throws -> BrainzResponse<MusicBrainz.UserTags> {
        try validateUUID(id)
        return try await http.get(MusicBrainz.UserTags.self, path: ["tag"], query: jsonQuery + queryItem("entity", entity.rawValue) + queryItem("id", id), authenticated: true)
    }
    public func userRating(entity: MusicBrainz.Entity, id: String) async throws -> BrainzResponse<MusicBrainz.UserRatings> {
        try validateUUID(id)
        return try await http.get(MusicBrainz.UserRatings.self, path: ["rating"], query: jsonQuery + queryItem("entity", entity.rawValue) + queryItem("id", id), authenticated: true)
    }
    private var jsonQuery: [URLQueryItem] { [.init(name: "fmt", value: "json")] }
}
