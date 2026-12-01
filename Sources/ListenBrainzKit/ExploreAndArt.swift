import BrainzKitCore
import Foundation

extension ListenBrainz {
    public enum FreshReleaseSort: String, Sendable { case releaseDate = "release_date", artist = "artist_credit_name", releaseName = "release_name", confidence }
    public struct FreshReleaseQuery: Sendable {
        public var sort: FreshReleaseSort?
        public var past: Bool?
        public var future: Bool?
        public var days: Int?
        public var releaseDate: String?
        public init(sort: FreshReleaseSort? = nil, past: Bool? = nil, future: Bool? = nil, days: Int? = nil, releaseDate: String? = nil) {
            self.sort = sort; self.past = past; self.future = future; self.days = days; self.releaseDate = releaseDate
        }
        func queryItems(user: Bool) throws -> [URLQueryItem] {
            if let days, !(1...90).contains(days) { throw BrainzError.validation("Fresh-release days must be between 1 and 90.") }
            guard user || sort != .confidence else { throw BrainzError.validation("Confidence sorting requires a user.") }
            guard !user || releaseDate == nil else { throw BrainzError.validation("Pivot dates apply only to sitewide fresh releases.") }
            if let releaseDate {
                let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"; f.isLenient = false
                guard let date = f.date(from: releaseDate), f.string(from: date) == releaseDate else { throw BrainzError.validation("Release pivot date must use YYYY-MM-DD.") }
            }
            return queryItem("sort", sort?.rawValue) + queryItem("past", past.map(String.init)) + queryItem("future", future.map(String.init)) + queryItem("days", days.map(String.init)) + queryItem("release_date", releaseDate)
        }
    }
    public struct RadioArtistQuery: Sendable {
        public var mode: RadioMode
        public var maximumSimilarArtists: Int?
        public var maximumRecordingsPerArtist: Int?
        public var popularityBegin: Int?
        public var popularityEnd: Int?
        public init(mode: RadioMode = .easy, maximumSimilarArtists: Int? = nil, maximumRecordingsPerArtist: Int? = nil, popularityBegin: Int? = nil, popularityEnd: Int? = nil) {
            self.mode = mode; self.maximumSimilarArtists = maximumSimilarArtists
            self.maximumRecordingsPerArtist = maximumRecordingsPerArtist; self.popularityBegin = popularityBegin; self.popularityEnd = popularityEnd
        }
        func queryItems() throws -> [URLQueryItem] {
            for value in [maximumSimilarArtists, maximumRecordingsPerArtist].compactMap({ $0 }) {
                guard value > 0 else { throw BrainzError.validation("Radio result limits must be positive.") }
            }
            for value in [popularityBegin, popularityEnd].compactMap({ $0 }) {
                guard (0...100).contains(value) else { throw BrainzError.validation("Popularity must be between 0 and 100.") }
            }
            return queryItem("mode", mode.rawValue) + queryItem("max_similar_artists", maximumSimilarArtists.map(String.init)) + queryItem("max_recordings_per_artist", maximumRecordingsPerArtist.map(String.init)) + queryItem("pop_begin", popularityBegin.map(String.init)) + queryItem("pop_end", popularityEnd.map(String.init))
        }
    }
    public struct ArtGrid: Encodable, Sendable {
        public var dimension: Int
        public var imageSize: Int
        public var background: String?
        public var skipMissing: Bool?
        public var showCAA: Bool?
        public var caption: Bool?
        public var tiles: [String]?
        public var releaseMBIDs: [String]?
        public var releaseGroupMBIDs: [String]?
        public var coverArtSize: Int?
        public init(dimension: Int, imageSize: Int, background: String? = nil, skipMissing: Bool? = nil, showCAA: Bool? = nil, caption: Bool? = nil, tiles: [String]? = nil, releaseMBIDs: [String]? = nil, releaseGroupMBIDs: [String]? = nil, coverArtSize: Int? = nil) {
            self.dimension = dimension; self.imageSize = imageSize; self.background = background
            self.skipMissing = skipMissing; self.showCAA = showCAA; self.caption = caption; self.tiles = tiles
            self.releaseMBIDs = releaseMBIDs; self.releaseGroupMBIDs = releaseGroupMBIDs; self.coverArtSize = coverArtSize
        }
        enum CodingKeys: String, CodingKey {
            case dimension, background, caption, tiles
            case imageSize = "image_size", skipMissing = "skip-missing", showCAA = "show-caa"
            case releaseMBIDs = "release_mbids", releaseGroupMBIDs = "release_group_mbids", coverArtSize = "cover_art_size"
        }
    }
    public struct YearArtOptions: Sendable {
        public var branding: Bool?
        public var showCaption: Bool?
        public var anonymous: Bool?
        public var backgroundColor1: String?
        public var backgroundColor2: String?
        public var accentColor: String?
        public var legacy: Bool?
        public init(branding: Bool? = nil, showCaption: Bool? = nil, anonymous: Bool? = nil, backgroundColor1: String? = nil, backgroundColor2: String? = nil, accentColor: String? = nil, legacy: Bool? = nil) {
            self.branding = branding; self.showCaption = showCaption; self.anonymous = anonymous
            self.backgroundColor1 = backgroundColor1; self.backgroundColor2 = backgroundColor2; self.accentColor = accentColor; self.legacy = legacy
        }
        var query: [URLQueryItem] {
            queryItem("branding", branding.map(String.init)) + queryItem("show-caption", showCaption.map(String.init))
                + queryItem("anonymous", anonymous.map(String.init)) + queryItem("bg-color-1", backgroundColor1)
                + queryItem("bg-color-2", backgroundColor2) + queryItem("accent-color", accentColor) + queryItem("legacy", legacy.map(String.init))
        }
    }
}

extension ListenBrainzClient {
    public func radio(tags: [String], operation: ListenBrainz.TagOperator = .or, popularityBegin: Int? = nil, popularityEnd: Int? = nil, count: Int? = nil) async throws -> BrainzResponse<[ListenBrainz.RadioRecording]> {
        guard !tags.isEmpty, tags.allSatisfy({ !$0.isEmpty }) else { throw BrainzError.validation("Radio requires nonempty tags.") }
        if let count, count <= 0 { throw BrainzError.validation("Radio count must be positive.") }
        for n in [popularityBegin, popularityEnd].compactMap({ $0 }) {
            guard (0...100).contains(n) else { throw BrainzError.validation("Popularity must be between 0 and 100.") }
        }
        return try await get([ListenBrainz.RadioRecording].self, ["lb-radio", "tags"], query: tags.map { .init(name: "tag", value: $0) } + queryItem("operator", operation.rawValue) + queryItem("pop_begin", popularityBegin.map(String.init)) + queryItem("pop_end", popularityEnd.map(String.init)) + queryItem("count", count.map(String.init)))
    }
    public func radio(artistID: String, query: ListenBrainz.RadioArtistQuery = .init()) async throws -> BrainzResponse<[String: [ListenBrainz.RadioRecording]]> {
        try validateUUID(artistID)
        return try await get([String: [ListenBrainz.RadioRecording]].self, ["lb-radio", "artist", artistID], query: query.queryItems())
    }
    public func radio(prompt: String, mode: ListenBrainz.RadioMode = .easy) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.RadioPayload>> {
        guard !prompt.isEmpty else { throw BrainzError.validation("Radio prompt cannot be empty.") }
        return try await get(ListenBrainz.Envelope<ListenBrainz.RadioPayload>.self, ["explore", "lb-radio"], query: queryItem("prompt", prompt) + queryItem("mode", mode.rawValue))
    }
    public func freshReleases(user: String? = nil, query: ListenBrainz.FreshReleaseQuery = .init()) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.FreshReleases>> {
        try await get(ListenBrainz.Envelope<ListenBrainz.FreshReleases>.self, user.map { ["user", $0, "fresh_releases"] } ?? ["explore", "fresh-releases"], query: query.queryItems(user: user != nil), slash: user == nil)
    }
    public func releases(color: String) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.ColorPayload>> {
        guard color.count == 6, color.allSatisfy({ $0.isHexDigit }) else { throw BrainzError.validation("Color must be six hexadecimal digits, without #.") }
        return try await get(ListenBrainz.Envelope<ListenBrainz.ColorPayload>.self, ["explore", "color", color])
    }
    public enum DonorOrder: String, Sendable, CaseIterable { case recent, biggest }
    public func donors(order: DonorOrder = .recent, page: ListenBrainz.CountPage? = nil) async throws -> BrainzResponse<[ListenBrainz.Donor]> {
        try await get([ListenBrainz.Donor].self, ["donors", order.rawValue], query: page?.queryItems() ?? [])
    }
    public func flairs() async throws -> BrainzResponse<[String: ListenBrainz.Flair]> {
        try await get([String: ListenBrainz.Flair].self, ["donors", "all-flairs"])
    }
    public func dumpInfo(id: Int? = nil) async throws -> BrainzResponse<ListenBrainz.DumpInfo> {
        if let id, id <= 0 { throw BrainzError.validation("Dump identifier must be positive.") }
        return try await get(ListenBrainz.DumpInfo.self, ["status", "get-dump-info"], query: queryItem("id", id.map(String.init)))
    }
    public func serviceStatus() async throws -> BrainzResponse<ListenBrainz.ServiceStatus> {
        try await get(ListenBrainz.ServiceStatus.self, ["status", "service-status"])
    }
    public func playlistStatus() async throws -> BrainzResponse<ListenBrainz.PlaylistStatus> {
        try await get(ListenBrainz.PlaylistStatus.self, ["status", "playlist-status"])
    }

    public func artGrid(_ grid: ListenBrainz.ArtGrid) async throws -> BrainzResponse<BinaryPayload> {
        guard grid.dimension > 0, grid.imageSize > 0 else { throw BrainzError.validation("Grid dimension and image size must be positive.") }
        try (grid.releaseMBIDs ?? []).forEach(validateUUID); try (grid.releaseGroupMBIDs ?? []).forEach(validateUUID)
        return try await http.binary(request: http.request(path: ["1", "art", "grid"], method: "POST", body: JSONEncoder().encode(grid), accept: "image/svg+xml", trailingSlash: true))
    }
    public func statisticsArt(user: String, range: ListenBrainz.StatisticsRange, dimension: Int, layout: Int, imageSize: Int, caption: Bool? = nil, skipMissing: Bool? = nil) async throws -> BrainzResponse<BinaryPayload> {
        try validateArt(dimension: dimension, layout: layout, imageSize: imageSize)
        return try await http.binary(request: http.request(path: ["1", "art", "grid-stats", user, range.rawValue, String(dimension), String(layout), String(imageSize)], query: queryItem("caption", caption.map(String.init)) + queryItem("skip-missing", skipMissing.map(String.init)), accept: "image/svg+xml"))
    }
    public func artistArt(artistID: String, dimension: Int, layout: Int, imageSize: Int, caption: Bool? = nil, skipMissing: Bool? = nil) async throws -> BrainzResponse<BinaryPayload> {
        try validateUUID(artistID); try validateArt(dimension: dimension, layout: layout, imageSize: imageSize)
        return try await http.binary(request: http.request(path: ["1", "art", "artist-grid", artistID, String(dimension), String(layout), String(imageSize)], query: queryItem("caption", caption.map(String.init)) + queryItem("skip-missing", skipMissing.map(String.init)), accept: "image/svg+xml"))
    }
    public func customArt(name: String, user: String, range: ListenBrainz.StatisticsRange, imageSize: Int) async throws -> BrainzResponse<BinaryPayload> {
        guard imageSize > 0 else { throw BrainzError.validation("Image size must be positive.") }
        return try await http.binary(request: http.request(path: ["1", "art", name, user, range.rawValue, String(imageSize)], accept: "image/svg+xml"))
    }
    public func yearInMusicArt(user: String, year: Int, options: ListenBrainz.YearArtOptions = .init()) async throws -> BrainzResponse<BinaryPayload?> {
        let result = try await http.execute(http.request(path: ["1", "art", "year-in-music", String(year), user], query: options.query, accept: "image/svg+xml"))
        return .init(value: result.metadata.status == 204 ? nil : .init(data: result.data, mediaType: result.metadata.mediaType), metadata: result.metadata)
    }
    public func playlistArt(id: String, dimension: Int, layout: Int) async throws -> BrainzResponse<BinaryPayload> {
        try validateUUID(id); try validateArt(dimension: dimension, layout: layout, imageSize: 1)
        return try await http.binary(request: http.request(path: ["1", "art", "playlist", id, String(dimension), String(layout)], method: "POST", accept: "image/svg+xml"))
    }
    public func playlistOpenGraph(id: String) async throws -> BrainzResponse<BinaryPayload> {
        try validateUUID(id)
        return try await http.binary(request: http.request(path: ["1", "art", "playlist", id, "opengraph"], accept: "image/png", trailingSlash: true))
    }
    private func validateArt(dimension: Int, layout: Int, imageSize: Int) throws {
        guard dimension > 0, layout >= 0, imageSize > 0 else { throw BrainzError.validation("Invalid grid dimension, layout, or image size.") }
    }
}
