import BrainzKitCore
import Foundation

extension ListenBrainzClient {
    public enum PlaylistList: String, Sendable, CaseIterable { case owned = "", createdFor = "createdfor", collaborator, recommendations }

    public func playlists(user: String, kind: PlaylistList = .owned, page: ListenBrainz.CountPage? = nil) async throws -> BrainzResponse<ListenBrainz.PlaylistPage> {
        guard kind != .recommendations || page == nil else { throw BrainzError.validation("Recommended playlists do not support pagination.") }
        let path = ["user", user, "playlists"] + (kind == .owned ? [] : [kind.rawValue])
        return try await get(ListenBrainz.PlaylistPage.self, path, query: page?.queryItems() ?? [])
    }
    public func searchPlaylists(query: String, user: String? = nil, includeGlobal: Bool = false, page: ListenBrainz.CountPage? = nil) async throws -> BrainzResponse<ListenBrainz.PlaylistPage> {
        guard query.count >= 3 else { throw BrainzError.validation("Playlist searches require at least three characters.") }
        let path = user.map { ["user", $0, "playlists", "search"] } ?? ["playlist", "search"]
        return try await get(ListenBrainz.PlaylistPage.self, path, query: queryItem("query", query) + (user == nil ? [] : queryItem("include_global", String(includeGlobal))) + (try page?.queryItems() ?? []))
    }
    public func playlist(id: String, fetchMetadata: Bool? = nil) async throws -> BrainzResponse<ListenBrainz.PlaylistDocument> {
        try validateUUID(id)
        return try await get(ListenBrainz.PlaylistDocument.self, ["playlist", id], query: queryItem("fetch_metadata", fetchMetadata.map(String.init)))
    }
    public func playlistXSPF(id: String, fetchMetadata: Bool? = nil) async throws -> BrainzResponse<BinaryPayload> {
        try validateUUID(id)
        return try await http.binary(request: http.request(path: ["1", "playlist", id, "xspf"], query: queryItem("fetch_metadata", fetchMetadata.map(String.init)), accept: "application/xspf+xml"))
    }
    /// Reads connected-service playlists without saving them to ListenBrainz.
    public func externalPlaylists(service: ListenBrainz.ExternalService) async throws -> BrainzResponse<[ListenBrainz.ExternalPlaylist]> {
        try await get([ListenBrainz.ExternalPlaylist].self, ["playlist", "import", service.rawValue], auth: true)
    }
    public func externalPlaylistTracks(service: ListenBrainz.ExternalService, playlistID: String) async throws -> BrainzResponse<ListenBrainz.PlaylistDocument> {
        try await get(ListenBrainz.PlaylistDocument.self, ["playlist", service.rawValue, playlistID, "tracks"], auth: true)
    }

    public func player(recordingIDs: [String], name: String? = nil, description: String? = nil) async throws -> BrainzResponse<ListenBrainz.PlaylistDocument> {
        try validateIDs(recordingIDs, maximum: 50)
        return try await http.json(ListenBrainz.PlaylistDocument.self, request: http.request(path: ["player"], query: queryItem("recording_mbids", recordingIDs.joined(separator: ",")) + queryItem("name", name) + queryItem("desc", description), method: "POST", trailingSlash: true))
    }
    public func player(releaseID: String) async throws -> BrainzResponse<ListenBrainz.PlaylistDocument> {
        try validateUUID(releaseID)
        return try await http.json(ListenBrainz.PlaylistDocument.self, request: http.request(path: ["player", "release", releaseID], method: "POST", trailingSlash: true))
    }

    public func userFeedback(user: String, score: Int? = nil, metadata: Bool? = nil, page: ListenBrainz.CountPage? = nil) async throws -> BrainzResponse<ListenBrainz.FeedbackPage> {
        if let score, ![-1, 1].contains(score) { throw BrainzError.validation("Feedback filter score must be -1 or 1.") }
        return try await get(ListenBrainz.FeedbackPage.self, ["feedback", "user", user, "get-feedback"], query: queryItem("score", score.map(String.init)) + queryItem("metadata", metadata.map(String.init)) + (try page?.queryItems() ?? []))
    }
    public func recordingFeedback(recordingID: String, isMSID: Bool = false, score: Int? = nil, page: ListenBrainz.CountPage? = nil) async throws -> BrainzResponse<ListenBrainz.FeedbackPage> {
        try validateUUID(recordingID)
        if let score, ![-1, 1].contains(score) { throw BrainzError.validation("Feedback filter score must be -1 or 1.") }
        return try await get(ListenBrainz.FeedbackPage.self, ["feedback", "recording", recordingID, isMSID ? "get-feedback" : "get-feedback-mbid"], query: queryItem("score", score.map(String.init)) + (try page?.queryItems() ?? []))
    }
    public func feedback(user: String, recordingIDs: [String] = [], recordingMSIDs: [String] = [], usePOST: Bool = true) async throws -> BrainzResponse<ListenBrainz.FeedbackPage> {
        try validateIDs(recordingIDs + recordingMSIDs)
        let path = ["feedback", "user", user, "get-feedback-for-recordings"]
        if usePOST {
            return try await post(ListenBrainz.FeedbackPage.self, path, body: ["recording_mbids": recordingIDs, "recording_msids": recordingMSIDs])
        }
        return try await get(ListenBrainz.FeedbackPage.self, path, query: (recordingIDs.isEmpty ? [] : queryItem("recording_mbids", recordingIDs.joined(separator: ","))) + (recordingMSIDs.isEmpty ? [] : queryItem("recording_msids", recordingMSIDs.joined(separator: ","))))
    }
    public func pin(id: Int) async throws -> BrainzResponse<ListenBrainz.PinResponse> {
        guard id > 0 else { throw BrainzError.validation("Pin identifier must be positive.") }
        return try await get(ListenBrainz.PinResponse.self, ["pin", String(id)])
    }
    public func pins(user: String, page: ListenBrainz.CountPage? = nil) async throws -> BrainzResponse<ListenBrainz.PinPage> {
        try await get(ListenBrainz.PinPage.self, [user, "pins"], query: page?.queryItems() ?? [])
    }
    public func followingPins(user: String, page: ListenBrainz.CountPage? = nil) async throws -> BrainzResponse<ListenBrainz.PinPage> {
        try await get(ListenBrainz.PinPage.self, [user, "pins", "following"], query: page?.queryItems() ?? [])
    }
    public func currentPin(user: String) async throws -> BrainzResponse<ListenBrainz.PinResponse> {
        try await get(ListenBrainz.PinResponse.self, [user, "pins", "current"])
    }

    public func recordingMetadata(ids: [String], includes: [ListenBrainz.MetadataInclude] = [], usePOST: Bool = false) async throws -> BrainzResponse<[String: ListenBrainz.Metadata]> {
        try validateIDs(ids)
        let inc = includes.map(\.rawValue).joined(separator: " ")
        if usePOST {
            struct Query: Encodable { let recording_mbids: [String]; let inc: String }
            return try await post([String: ListenBrainz.Metadata].self, ["metadata", "recording"], body: Query(recording_mbids: ids, inc: inc), slash: true)
        }
        return try await get([String: ListenBrainz.Metadata].self, ["metadata", "recording"], query: queryItem("recording_mbids", ids.joined(separator: ",")) + queryItem("inc", inc), slash: true)
    }
    public func releaseGroupMetadata(ids: [String], includes: [ListenBrainz.MetadataInclude] = []) async throws -> BrainzResponse<[String: ListenBrainz.Metadata]> {
        try validateIDs(ids)
        return try await get([String: ListenBrainz.Metadata].self, ["metadata", "release_group"], query: queryItem("release_group_mbids", ids.joined(separator: ",")) + queryItem("inc", includes.map(\.rawValue).joined(separator: " ")), slash: true)
    }
    public func artistMetadata(ids: [String], includes: [ListenBrainz.MetadataInclude] = []) async throws -> BrainzResponse<[ListenBrainz.MetadataArtist]> {
        try validateIDs(ids)
        return try await get([ListenBrainz.MetadataArtist].self, ["metadata", "artist"], query: queryItem("artist_mbids", ids.joined(separator: ",")) + queryItem("inc", includes.map(\.rawValue).joined(separator: " ")), slash: true)
    }
    public func lookupRecording(_ recording: ListenBrainz.RecordingLookup, metadata: Bool = false, includes: [ListenBrainz.MetadataInclude] = []) async throws -> BrainzResponse<ListenBrainz.LookupResult> {
        try recording.validate()
        return try await get(ListenBrainz.LookupResult.self, ["metadata", "lookup"], query: queryItem("artist_name", recording.artistName) + queryItem("recording_name", recording.recordingName) + queryItem("release_name", recording.releaseName) + queryItem("metadata", String(metadata)) + queryItem("inc", includes.map(\.rawValue).joined(separator: " ")), auth: true, slash: true)
    }
    public func lookupRecordings(_ recordings: [ListenBrainz.RecordingLookup]) async throws -> BrainzResponse<[ListenBrainz.LookupResult]> {
        guard (1...50).contains(recordings.count) else { throw BrainzError.validation("Bulk metadata lookup requires 1 to 50 recordings.") }
        try recordings.forEach { try $0.validate() }
        return try await post([ListenBrainz.LookupResult].self, ["metadata", "lookup"], body: ["recordings": recordings], auth: true, slash: true)
    }
    public func manualMapping(recordingMSID: String) async throws -> BrainzResponse<ListenBrainz.ManualMappingResponse> {
        try validateUUID(recordingMSID)
        return try await get(ListenBrainz.ManualMappingResponse.self, ["metadata", "get_manual_mapping"], query: queryItem("recording_msid", recordingMSID), auth: true, slash: true)
    }

    public enum PopularityEntity: String, Sendable, CaseIterable { case recording, artist, release, releaseGroup = "release-group" }
    public func popularity(_ entity: PopularityEntity, ids: [String]) async throws -> BrainzResponse<[ListenBrainz.Popularity]> {
        try validateIDs(ids)
        return try await post([ListenBrainz.Popularity].self, ["popularity", entity.rawValue], body: [entity.rawValue.replacingOccurrences(of: "-", with: "_") + "_mbids": ids])
    }
    public func topRecordings(artistID: String) async throws -> BrainzResponse<[ListenBrainz.PopularRecording]> {
        try validateUUID(artistID)
        return try await get([ListenBrainz.PopularRecording].self, ["popularity", "top-recordings-for-artist", artistID])
    }
    public func topReleaseGroups(artistID: String) async throws -> BrainzResponse<[ListenBrainz.Metadata]> {
        try validateUUID(artistID)
        return try await get([ListenBrainz.Metadata].self, ["popularity", "top-release-groups-for-artist", artistID])
    }
}
