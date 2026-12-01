import BrainzKit
import Foundation
import Testing

@Suite struct SubmissionTests {
    private var metadata: ListenBrainz.TrackMetadata {
        .init(artistName: "Example Artist", trackName: "Example Track", releaseName: "Example Album", additionalInfo: ["recording_mbid": .string(sampleID), "duration_ms": .integer(180_000)])
    }

    @Test func threeSubmissionModes() async throws {
        let transport = MockTransport(Array(repeating: .response("{\"status\":\"ok\",\"recording_msid\":\"msid\"}"), count: 3))
        let client = try ListenBrainzClient(configuration: configuration(transport), userToken: "user-token")
        let complete = ListenBrainz.CompletedListen(listenedAt: 1_700_000_000, trackMetadata: metadata)
        #expect(try await client.submitListen(complete).value.status == "ok")
        #expect(try await client.submitPlayingNow(.init(trackMetadata: metadata), returnMSID: true).value.recordingMsid == "msid")
        _ = try await client.importListens([complete, complete])
        let requests = await transport.requests
        for (index, request) in requests.enumerated() {
            #expect(request.httpMethod == "POST")
            #expect(request.url?.path == "/api/1/submit-listens")
            #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
            #expect(request.value(forHTTPHeaderField: "Authorization") == "Token user-token")
            let body = try #require(request.httpBody)
            let object = try #require(JSONSerialization.jsonObject(with: body) as? [String: Any])
            #expect(object["listen_type"] as? String == ["single", "playing_now", "import"][index])
            let payload = try #require(object["payload"] as? [[String: Any]])
            #expect(payload.count == (index == 2 ? 2 : 1))
            if index == 1 { #expect(payload[0]["listened_at"] == nil); #expect(request.url?.query == "return_msid=true") }
            else { #expect(payload[0]["listened_at"] as? Int64 == 1_700_000_000) }
        }
    }

    @Test func submissionsNeverRetry() async throws {
        for failure in [MockTransport.Step.response("{}", 503), .failure(.timedOut)] {
            let transport = MockTransport([failure, .response("{\"status\":\"ok\"}")])
            let client = try ListenBrainzClient(configuration: configuration(transport, retries: 2), userToken: "token")
            await #expect(throws: (any Error).self) { try await client.submitListen(.init(listenedAt: 1_700_000_000, trackMetadata: metadata)) }
            #expect(await transport.requests.count == 1)
        }
    }

    @Test func validateBeforeSending() async throws {
        let transport = MockTransport([])
        let client = try ListenBrainzClient(configuration: configuration(transport), userToken: "token")
        await #expect(throws: BrainzError.self) { try await client.importListens([]) }
        await #expect(throws: BrainzError.self) { try await client.importListens(Array(repeating: .init(listenedAt: 1_700_000_000, trackMetadata: metadata), count: 1001)) }
        for timestamp in [Int64(0), Int64.max] {
            await #expect(throws: BrainzError.self) { try await client.submitListen(.init(listenedAt: timestamp, trackMetadata: metadata)) }
        }
        var invalid = metadata; invalid.artistName = " \n"
        await #expect(throws: BrainzError.self) { try await client.submitPlayingNow(.init(trackMetadata: invalid)) }
        invalid = metadata; invalid.additionalInfo = ["tags": .array(Array(repeating: .string("rock"), count: 51))]
        await #expect(throws: BrainzError.self) { try await client.submitPlayingNow(.init(trackMetadata: invalid)) }
        invalid = metadata; invalid.additionalInfo = ["duration": .integer(180), "duration_ms": .integer(180_000)]
        await #expect(throws: BrainzError.self) { try await client.submitPlayingNow(.init(trackMetadata: invalid)) }
        invalid = metadata; invalid.additionalInfo = ["recording_mbid": .string("invalid")]
        await #expect(throws: BrainzError.self) { try await client.submitPlayingNow(.init(trackMetadata: invalid)) }
        invalid = metadata; invalid.additionalInfo = ["tags": .array([.string(String(repeating: "é", count: 65))])]
        await #expect(throws: BrainzError.self) { try await client.submitPlayingNow(.init(trackMetadata: invalid)) }
        invalid = metadata; invalid.additionalInfo = ["duration_ms": .integer(0)]
        await #expect(throws: BrainzError.self) { try await client.submitPlayingNow(.init(trackMetadata: invalid)) }
        let anonymous = try ListenBrainzClient(configuration: configuration(transport))
        await #expect(throws: BrainzError.self) { try await anonymous.submitPlayingNow(.init(trackMetadata: metadata)) }
        #expect(await transport.requests.isEmpty)
    }

    @Test func maximumImportBatchAndEncodedListenBoundary() async throws {
        let transport = MockTransport([.response("{\"status\":\"ok\"}"), .response("{\"status\":\"ok\"}")])
        let client = try ListenBrainzClient(configuration: configuration(transport), userToken: "token")
        _ = try await client.importListens(Array(repeating: .init(listenedAt: 1_700_000_000, trackMetadata: metadata), count: 1000))
        var boundary = ListenBrainz.PlayingNow(trackMetadata: .init(artistName: "Artist", trackName: ""))
        let overhead = try JSONEncoder().encode(boundary).count
        boundary.trackMetadata.trackName = String(repeating: "x", count: 10_240 - overhead)
        #expect(try JSONEncoder().encode(boundary).count == 10_240)
        _ = try await client.submitPlayingNow(boundary)
        boundary.trackMetadata.trackName += "x"
        await #expect(throws: BrainzError.self) { try await client.submitPlayingNow(boundary) }
        #expect(await transport.requests.count == 2)
    }
}
