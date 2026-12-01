import BrainzKitCore
import Foundation

extension ListenBrainzClient {
    public func searchUsers(_ term: String) async throws -> BrainzResponse<ListenBrainz.UserSearch> {
        guard !term.isEmpty else { throw BrainzError.validation("Search term cannot be empty.") }
        return try await get(ListenBrainz.UserSearch.self, ["search", "users"], query: queryItem("search_term", term), slash: true)
    }
    public func listens(user: String, query: ListenBrainz.ListenQuery = .init()) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.ListensPayload>> {
        try await get(ListenBrainz.Envelope<ListenBrainz.ListensPayload>.self, ["user", user, "listens"], query: query.queryItems())
    }
    public func listenCount(user: String) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.CountPayload>> {
        try await get(ListenBrainz.Envelope<ListenBrainz.CountPayload>.self, ["user", user, "listen-count"])
    }
    public func playingNow(user: String) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.ListensPayload>> {
        try await get(ListenBrainz.Envelope<ListenBrainz.ListensPayload>.self, ["user", user, "playing-now"])
    }
    public func similarUsers(user: String) async throws -> BrainzResponse<ListenBrainz.Envelope<[ListenBrainz.SimilarUser]>> {
        try await get(ListenBrainz.Envelope<[ListenBrainz.SimilarUser]>.self, ["user", user, "similar-users"])
    }
    public func similarity(user: String, to other: String) async throws -> BrainzResponse<ListenBrainz.Envelope<ListenBrainz.SimilarUser>?> {
        try await http.optionalJSON(ListenBrainz.Envelope<ListenBrainz.SimilarUser>.self, request: http.request(path: ["1", "user", user, "similar-to", other]))
    }
    public func validateToken() async throws -> BrainzResponse<ListenBrainz.TokenValidation> {
        try await get(ListenBrainz.TokenValidation.self, ["validate-token"], auth: true)
    }
    public func services(user: String) async throws -> BrainzResponse<ListenBrainz.Services> {
        try await get(ListenBrainz.Services.self, ["user", user, "services"], auth: true)
    }
    public func latestImport(user: String) async throws -> BrainzResponse<ListenBrainz.LatestImport> {
        try await get(ListenBrainz.LatestImport.self, ["latest-import"], query: queryItem("user_name", user))
    }
    public func exports() async throws -> BrainzResponse<[ListenBrainz.Export]> {
        try await get([ListenBrainz.Export].self, ["export", "list"], auth: true)
    }
    public func export(id: Int) async throws -> BrainzResponse<ListenBrainz.Export> {
        guard id > 0 else { throw BrainzError.validation("Export identifier must be positive.") }
        return try await get(ListenBrainz.Export.self, ["export", String(id)], auth: true)
    }
    public func downloadExport(id: Int, to destination: URL) async throws -> BrainzResponse<URL> {
        guard id > 0 else { throw BrainzError.validation("Export identifier must be positive.") }
        return try await http.download(request: http.request(path: ["1", "export", String(id), "download"], authenticated: true, accept: "application/zip"), to: destination)
    }

    /// Submit only after playback has satisfied ListenBrainz's listening threshold.
    public func submitListen(_ listen: ListenBrainz.CompletedListen) async throws -> BrainzResponse<ListenBrainz.SubmissionResult> {
        try validate(listen)
        return try await submit(type: "single", payload: [listen])
    }
    public func submitPlayingNow(_ listen: ListenBrainz.PlayingNow, returnMSID: Bool = false) async throws -> BrainzResponse<ListenBrainz.SubmissionResult> {
        try validateMetadata(listen.trackMetadata)
        try validateSize(listen)
        return try await submit(type: "playing_now", payload: [listen], query: returnMSID ? queryItem("return_msid", "true") : [])
    }
    public func importListens(_ listens: [ListenBrainz.CompletedListen]) async throws -> BrainzResponse<ListenBrainz.SubmissionResult> {
        guard (1...1000).contains(listens.count) else { throw BrainzError.validation("Import batches must contain between 1 and 1000 listens.") }
        try listens.forEach(validate)
        return try await submit(type: "import", payload: listens)
    }

    private struct Submission<Item: Encodable>: Encodable {
        let listenType: String
        let payload: [Item]
        enum CodingKeys: String, CodingKey { case listenType = "listen_type", payload }
    }
    private func submit<T: Encodable>(type: String, payload: [T], query: [URLQueryItem] = []) async throws -> BrainzResponse<ListenBrainz.SubmissionResult> {
        let data = try JSONEncoder().encode(Submission(listenType: type, payload: payload))
        guard data.count < 10_240_000 else { throw BrainzError.validation("Submission must be smaller than 10,240,000 bytes.") }
        return try await http.json(ListenBrainz.SubmissionResult.self, request: http.request(path: ["1", "submit-listens"], query: query, method: "POST", body: data, authenticated: true), safeToRetry: false)
    }
    private func validate(_ listen: ListenBrainz.CompletedListen) throws {
        guard listen.listenedAt >= 1_033_430_400, Double(listen.listenedAt) < Date().timeIntervalSince1970.rounded(.down) + 3600 else {
            throw BrainzError.validation("Listen timestamp is outside the supported UTC epoch range.")
        }
        try validateMetadata(listen.trackMetadata)
        try validateSize(listen)
    }
    private func validateSize<T: Encodable>(_ value: T) throws {
        guard try JSONEncoder().encode(value).count <= 10_240 else { throw BrainzError.validation("A listen cannot exceed 10,240 encoded bytes.") }
    }
    private func validateMetadata(_ metadata: ListenBrainz.TrackMetadata) throws {
        guard !metadata.artistName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !metadata.trackName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw BrainzError.validation("Artist and track names cannot be empty.")
        }
        guard metadata.mbidMapping == nil else { throw BrainzError.validation("mbid_mapping is response-only metadata.") }
        let info = metadata.additionalInfo ?? [:]
        if let tags = info["tags"] {
            guard case .array(let values) = tags, values.count <= 50,
                  values.allSatisfy({ if case .string(let s) = $0 { return s.unicodeScalars.count <= 64 }; return false }) else {
                throw BrainzError.validation("Tags must contain at most 50 strings, each at most 64 characters.")
            }
        }
        guard info["duration"] == nil || info["duration_ms"] == nil else { throw BrainzError.validation("Specify duration or duration_ms, not both.") }
        for (key, maximum) in [("duration", Int64(2_073_600)), ("duration_ms", Int64(2_073_600_000))] {
            if let value = info[key] {
                guard case .integer(let n) = value, n > 0, n <= maximum else { throw BrainzError.validation("Invalid duration metadata.") }
            }
        }
        for key in ["recording_mbid", "release_mbid", "release_group_mbid"] {
            if let value = info[key] {
                guard case .string(let id) = value else { throw BrainzError.validation("MBID metadata must be a UUID string.") }
                try validateUUID(id)
            }
        }
        if let value = info["artist_mbids"] {
            guard case .array(let ids) = value else { throw BrainzError.validation("artist_mbids must be a UUID array.") }
            for id in ids {
                guard case .string(let id) = id else { throw BrainzError.validation("artist_mbids must be a UUID array.") }
                try validateUUID(id)
            }
        }
    }
}
