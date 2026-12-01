import BrainzKit
import Foundation
import Testing

/// Never runs in the ordinary offline suite. No mutations or tokens are used.
@Suite(.enabled(if: ProcessInfo.processInfo.environment["BRAINZKIT_LIVE_TESTS"] == "1"))
struct LiveSmokeTests {
    private func identity() throws -> ApplicationIdentity {
        let contact = try #require(ProcessInfo.processInfo.environment["BRAINZKIT_CONTACT"])
        return try .init(name: "BrainzKitSmokeTests", version: "0.1", contact: contact)
    }
    @Test func musicBrainz() async throws {
        let client = try MusicBrainzClient(application: identity())
        #expect(try await client.artist(id: sampleID).value.id == sampleID)
    }
    @Test func critiqueBrainz() async throws {
        let client = try CritiqueBrainzClient(application: identity())
        #expect(try await client.languages().value.languages.contains("en"))
    }
    @Test func bookBrainz() async throws {
        let client = try BookBrainzClient(application: identity())
        #expect(try await client.search(query: "Tolkien", type: .author, size: 1).metadata.status == 200)
    }
    @Test func listenBrainz() async throws {
        let client = try ListenBrainzClient(application: identity())
        #expect(try await client.searchUsers("rob").metadata.status == 200)
    }
}
