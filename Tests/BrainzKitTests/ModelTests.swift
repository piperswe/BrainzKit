import BrainzKit
import Foundation
import Testing

@Suite struct ModelTests {
    @Test func musicBrainzRelationshipsAndReleaseTracks() async throws {
        let transport = MockTransport([.data(try fixture("mb-Artist")), .data(try fixture("mb-Release"))])
        let client = try MusicBrainzClient(configuration: configuration(transport))
        let artist = try await client.artist(id: sampleID).value
        #expect(artist.sortName == "Example, The")
        #expect(artist.lifeSpan?.begin?.month == 9)
        #expect(artist.aliases?.first?.primary == true)
        let release = try await client.release(id: sampleID).value
        #expect(release.artistCredit?.first?.joinphrase == " & ")
        #expect(release.media?.first?.tracks?.first?.recording?.length == 180_000)
        let relationship = Data("{\"type\":\"new relation\",\"target-type\":\"artist\",\"artist\":{\"id\":\"\(sampleID)\",\"name\":\"Related\"},\"attributes\":[\"live\"]}".utf8)
        let relation = try JSONDecoder().decode(MusicBrainz.Relation.self, from: relationship)
        #expect(relation.artist?.name == "Related")
    }
    @Test func releaseDecodesNumericRecordingPlaceCoordinates() async throws {
        let data = Data("""
            {"id":"release","media":[{"tracks":[{"id":"track","recording":{"id":"recording","relations":[
                {"type":"recorded at","place":{"id":"place","name":"Studio","coordinates":{"latitude":40.7535,"longitude":-73.9708}}}
            ]}}]}]}
            """.utf8)
        let client = try MusicBrainzClient(configuration: configuration(MockTransport([.data(data)])))
        let release = try await client.release(id: sampleID).value
        let place = release.media?.first?.tracks?.first?.recording?.relations?.first?.place
        #expect(place?.name == "Studio")
        #expect(place?.coordinates == .init(latitude: "40.7535", longitude: "-73.9708"))
    }

    @Test func coordinatesPreserveStringsAndMissingValues() throws {
        let decoder = JSONDecoder()
        let string = try decoder.decode(MusicBrainz.Coordinates.self, from: Data(#"{"latitude":"-33.8600","longitude":null}"#.utf8))
        #expect(string == .init(latitude: "-33.8600"))
        let zero = try decoder.decode(MusicBrainz.Coordinates.self, from: Data(#"{"longitude":0}"#.utf8))
        #expect(zero == .init(longitude: "0"))
        let encoded = try JSONEncoder().encode(zero)
        #expect(try decoder.decode([String: String].self, from: encoded) == ["longitude": "0"])
        #expect(throws: DecodingError.self) {
            try decoder.decode(MusicBrainz.Coordinates.self, from: Data(#"{"longitude":true}"#.utf8))
        }
    }

    @Test func missingFieldsAndUnknownValues() throws {
        let artist = try JSONDecoder().decode(MusicBrainz.Artist.self, from: Data("{\"id\":\"\(sampleID)\",\"type\":\"New kind\",\"gender\":null,\"future\":true}".utf8))
        #expect(artist.name == nil); #expect(artist.type == "New kind")
        #expect(throws: DecodingError.self) { try JSONDecoder().decode(MusicBrainz.Artist.self, from: Data("{}".utf8)) }
        let review = try JSONDecoder().decode(CritiqueBrainz.ReviewResponse.self, from: fixture("cb-review"))
        #expect(review.review.created?.date != nil); #expect(review.review.user?.displayName == "Reader")
    }
    @Test func listenMetadataAndExports() throws {
        let listens = try JSONDecoder().decode(ListenBrainz.Envelope<ListenBrainz.ListensPayload>.self, from: fixture("lb-listens"))
        #expect(listens.payload.listens.first?.trackMetadata.additionalInfo?["custom_boolean"] == .bool(true))
        let exports = try JSONDecoder().decode([ListenBrainz.Export].self, from: fixture("lb-exports"))
        #expect(exports.first?.availableUntil?.date != nil)
        let stats = try JSONDecoder().decode(ListenBrainz.Envelope<ListenBrainz.StatisticsPayload>.self, from: fixture("lb-statistics"))
        #expect(stats.payload.dailyActivity?["Monday"]?.first?.listenCount == 5)
        let feed = try JSONDecoder().decode(ListenBrainz.Envelope<ListenBrainz.Feed>.self, from: fixture("lb-feed"))
        #expect(feed.payload.events.first?.created == 1_700_000_000.5)
    }
    @Test func discLookupVariants() throws {
        let decoder = JSONDecoder()
        let stub = try decoder.decode(MusicBrainz.DiscLookup.self, from: fixture("mb-CDStub"))
        // Minimal catalog fixture has no tracks; a real stub is recognized by its tracks key.
        if case .disc = stub {} else { Issue.record("Expected a known disc") }
        let data = Data("{\"id\":\"disc\",\"title\":\"Stub\",\"tracks\":[{\"title\":\"Track\",\"length\":180000}]}".utf8)
        if case .cdStub(let value) = try decoder.decode(MusicBrainz.DiscLookup.self, from: data) { #expect(value.tracks?.count == 1) }
        else { Issue.record("Expected a CD stub") }
        if case .releases(let page) = try decoder.decode(MusicBrainz.DiscLookup.self, from: Data("{\"releases\":[{\"id\":\"\(sampleID)\",\"title\":\"Fuzzy\"}]}".utf8)) { #expect(page.items.first?.title == "Fuzzy") }
        else { Issue.record("Expected fuzzy releases") }
    }
    @Test func invalidQueriesMakeNoRequests() async throws {
        let transport = MockTransport([]); let c = try Clients(transport)
        await #expect(throws: BrainzError.self) { try await c.mb.search(MusicBrainz.Genre.self, query: "rock") }
        await #expect(throws: BrainzError.self) { try await c.mb.browse(MusicBrainz.Artist.self, by: MusicBrainz.BrowseSource(.label, id: sampleID)) }
        await #expect(throws: BrainzError.self) { try await c.bb.browseAuthors(.init()) }
        await #expect(throws: BrainzError.self) { try await c.bb.browseAuthors(.init(author: sampleID, work: sampleID)) }
        await #expect(throws: BrainzError.self) { try await c.lb.listens(user: "u", query: .init(before: 2, after: 1)) }
        await #expect(throws: BrainzError.self) { try await c.lb.statistics(.dailyActivity) }
        await #expect(throws: BrainzError.self) { try await c.cb.users(page: PageRequest(limit: 51)) }
        #expect(await transport.requests.isEmpty)
    }
}
