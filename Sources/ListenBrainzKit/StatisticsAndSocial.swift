import BrainzKitCore
import Foundation

extension ListenBrainzClient {
    public enum Statistic: String, Sendable, CaseIterable {
        case artists, releases, releaseGroups = "release-groups", recordings
        case listeningActivity = "listening-activity", artistActivity = "artist-activity", eraActivity = "era-activity"
        case artistEvolution = "artist-evolution-activity", dailyActivity = "daily-activity", artistMap = "artist-map"
        var paginated: Bool { [.artists, .releases, .releaseGroups, .recordings].contains(self) }
    }
    /// A nil user requests sitewide statistics. A documented 204 produces a nil value.
    public func statistics(_ statistic: Statistic, user: String? = nil, query: ListenBrainz.StatisticsQuery = .init()) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?> {
        guard user != nil || statistic != .dailyActivity else { throw BrainzError.validation("Daily activity is available only for individual users.") }
        let path = ["1", "stats"] + (user.map { ["user", $0] } ?? ["sitewide"]) + [statistic.rawValue]
        return try await http.optionalJSON(ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>.self, request: http.request(path: path, query: query.queryItems(paginated: statistic.paginated)))
    }
    public func genreActivity(user: String) async throws -> BrainzResponse<ListenBrainz.GenreActivityResponse> {
        try await get(ListenBrainz.GenreActivityResponse.self, ["stats", "user", user, "genre-activity"])
    }
    public enum ListenerEntity: String, Sendable, CaseIterable { case artist, releaseGroup = "release-group" }
    public func listeners(_ entity: ListenerEntity, id: String, range: ListenBrainz.StatisticsRange? = nil) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>?> {
        try validateUUID(id)
        return try await http.optionalJSON(ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>.self, request: http.request(path: ["1", "stats", entity.rawValue, id, "listeners"], query: queryItem("range", range?.rawValue)))
    }
    public func yearInMusic(user: String, year: Int? = nil, legacy: Bool = false) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.YearInMusic>?> {
        guard !legacy || year != nil else { throw BrainzError.validation("Legacy year-in-music requires a year.") }
        if let year, year < 2002 { throw BrainzError.validation("Invalid year-in-music year.") }
        let path = ["1", "stats", "user", user, "year-in-music"] + (legacy ? ["legacy"] : []) + (year.map { [String($0)] } ?? [])
        return try await http.optionalJSON(ListenBrainz.Envelope<ListenBrainz.YearInMusic>.self, request: http.request(path: path))
    }
    public func recommendations(user: String, page: ListenBrainz.CountPage? = nil) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.RecommendationPayload>?> {
        try await http.optionalJSON(ListenBrainz.Envelope<ListenBrainz.RecommendationPayload>.self, request: http.request(path: ["1", "cf", "recommendation", "user", user, "recording"], query: page?.queryItems() ?? []))
    }
    public func recommendationFeedback(user: String, rating: String? = nil, page: ListenBrainz.CountPage? = nil) async throws -> BrainzResponse<ListenBrainz.RecommendationFeedbackPage> {
        try await get(ListenBrainz.RecommendationFeedbackPage.self, ["recommendation", "feedback", "user", user], query: queryItem("rating", rating) + (try page?.queryItems() ?? []))
    }
    public func recommendationFeedback(user: String, recordingIDs: [String]) async throws -> BrainzResponse<ListenBrainz.RecommendationFeedbackPage> {
        try validateIDs(recordingIDs)
        return try await get(ListenBrainz.RecommendationFeedbackPage.self, ["recommendation", "feedback", "user", user, "recordings"], query: queryItem("mbids", recordingIDs.joined(separator: ",")))
    }
    public func followers(user: String) async throws -> BrainzResponse<ListenBrainz.Followers> {
        try await get(ListenBrainz.Followers.self, ["user", user, "followers"])
    }
    public func following(user: String) async throws -> BrainzResponse<ListenBrainz.Followers> {
        try await get(ListenBrainz.Followers.self, ["user", user, "following"])
    }
    public enum FeedKind: String, Sendable, CaseIterable { case events = "", followingListens = "following", similarListens = "similar" }
    public func feed(user: String, kind: FeedKind = .events, query: ListenBrainz.ListenQuery = .init()) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.Feed>> {
        let path = ["user", user, "feed", "events"] + (kind == .events ? [] : ["listens", kind.rawValue])
        return try await get(ListenBrainz.Envelope<ListenBrainz.Feed>.self, path, query: query.queryItems(), auth: true)
    }
    public func feedEvent(user: String, id: Int) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.Feed>> {
        guard id > 0 else { throw BrainzError.validation("Event identifier must be positive.") }
        return try await get(ListenBrainz.Envelope<ListenBrainz.Feed>.self, ["user", user, "feed", "events", String(id)], auth: true)
    }
}
