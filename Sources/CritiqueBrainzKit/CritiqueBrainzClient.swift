@_exported import BrainzKitCore
import Foundation

public enum CritiqueBrainz {
    public enum EntityTypeTag: Sendable {}
    public typealias EntityType = OpenString<EntityTypeTag>
    public enum Sort: String, Sendable { case popularity, publishedOn = "published_on" }
    public enum SortOrder: String, Sendable { case ascending = "asc", descending = "desc" }
    public enum ReviewType: String, Sendable { case review, rating }

    public struct ReviewFilter: Sendable {
        public var entityID: String?
        public var entityType: EntityType?
        public var userID: String?
        public var language: String?
        public var sort: Sort?
        public var sortOrder: SortOrder?
        public var reviewType: ReviewType?
        public var includeMetadata: Bool?
        public init(entityID: String? = nil, entityType: EntityType? = nil, userID: String? = nil, language: String? = nil, sort: Sort? = nil, sortOrder: SortOrder? = nil, reviewType: ReviewType? = nil, includeMetadata: Bool? = nil) {
            self.entityID = entityID; self.entityType = entityType; self.userID = userID; self.language = language
            self.sort = sort; self.sortOrder = sortOrder; self.reviewType = reviewType; self.includeMetadata = includeMetadata
        }
        func queryItems() throws -> [URLQueryItem] {
            if let entityID { try validateUUID(entityID) }; if let userID { try validateUUID(userID) }
            return queryItem("entity_id", entityID) + queryItem("entity_type", entityType?.rawValue)
                + queryItem("user_id", userID) + queryItem("language", language)
                + queryItem("sort", sort?.rawValue) + queryItem("sort_order", sortOrder?.rawValue)
                + queryItem("review_type", reviewType?.rawValue) + queryItem("include_metadata", includeMetadata.map(String.init))
        }
    }
}

public struct CritiqueBrainzClient: Sendable {
    private let http: BrainzHTTPClient
    public init(configuration: ClientConfiguration, accessToken: String? = nil) throws {
        http = try BrainzHTTPClient(configuration: configuration, token: accessToken)
    }
    public init(application: ApplicationIdentity, accessToken: String? = nil, baseURL: URL = URL(string: "https://critiquebrainz.org/ws/1")!) throws {
        try self.init(configuration: ClientConfiguration(application: application, baseURL: baseURL), accessToken: accessToken)
    }
    public func languages() async throws -> BrainzResponse<CritiqueBrainz.Languages> {
        try await http.get(CritiqueBrainz.Languages.self, path: ["review", "languages"])
    }
    public func reviews(filter: CritiqueBrainz.ReviewFilter = .init(), page: PageRequest? = nil) async throws -> BrainzResponse<CritiqueBrainz.ReviewPage> {
        if let page { try page.validate(maximum: 50, minimum: 0) }
        return try await http.get(CritiqueBrainz.ReviewPage.self, path: ["review"], query: filter.queryItems() + (page?.queryItems ?? []), trailingSlash: true)
    }
    public func review(id: String) async throws -> BrainzResponse<CritiqueBrainz.ReviewResponse> {
        try validateUUID(id)
        return try await http.get(CritiqueBrainz.ReviewResponse.self, path: ["review", id])
    }
    public func reviews(ids: [String]) async throws -> BrainzResponse<CritiqueBrainz.BatchReviews> {
        guard !ids.isEmpty else { throw BrainzError.validation("Review identifiers cannot be empty.") }
        try ids.forEach(validateUUID)
        return try await http.get(CritiqueBrainz.BatchReviews.self, path: ["reviews"], query: queryItem("review_ids", ids.joined(separator: ",")), trailingSlash: true)
    }
    public func revisions(reviewID: String) async throws -> BrainzResponse<CritiqueBrainz.Revisions> {
        try validateUUID(reviewID)
        return try await http.get(CritiqueBrainz.Revisions.self, path: ["review", reviewID, "revisions"])
    }
    public func revision(reviewID: String, number: Int) async throws -> BrainzResponse<CritiqueBrainz.RevisionResponse> {
        try validateUUID(reviewID)
        guard number > 0 else { throw BrainzError.validation("Revision number must be positive.") }
        return try await http.get(CritiqueBrainz.RevisionResponse.self, path: ["review", reviewID, "revisions", String(number)])
    }
    public func vote(reviewID: String) async throws -> BrainzResponse<CritiqueBrainz.VoteResponse> {
        try validateUUID(reviewID)
        return try await http.get(CritiqueBrainz.VoteResponse.self, path: ["review", reviewID, "vote"], authenticated: true)
    }
    public func users(page: PageRequest? = nil) async throws -> BrainzResponse<CritiqueBrainz.UserPage> {
        if let page { try page.validate(maximum: 50, minimum: 0) }
        return try await http.get(CritiqueBrainz.UserPage.self, path: ["user"], query: page?.queryItems ?? [], trailingSlash: true)
    }
    public func user(id: String) async throws -> BrainzResponse<CritiqueBrainz.UserResponse> {
        try validateUUID(id)
        return try await http.get(CritiqueBrainz.UserResponse.self, path: ["user", id])
    }
    public func currentUser(includes: [String] = []) async throws -> BrainzResponse<CritiqueBrainz.UserResponse> {
        try await http.get(CritiqueBrainz.UserResponse.self, path: ["user", "me"], query: includes.isEmpty ? [] : queryItem("inc", includes.joined(separator: ",")), authenticated: true)
    }
    public func currentUserReviews() async throws -> BrainzResponse<CritiqueBrainz.ReviewPage> {
        try await http.get(CritiqueBrainz.ReviewPage.self, path: ["user", "me", "reviews"], authenticated: true)
    }
    public func applications() async throws -> BrainzResponse<CritiqueBrainz.Applications> {
        try await http.get(CritiqueBrainz.Applications.self, path: ["user", "me", "applications"], authenticated: true)
    }
    public func tokens() async throws -> BrainzResponse<CritiqueBrainz.Tokens> {
        try await http.get(CritiqueBrainz.Tokens.self, path: ["user", "me", "tokens"], authenticated: true)
    }
}
