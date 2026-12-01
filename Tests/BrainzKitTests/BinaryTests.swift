import BrainzKit
import Foundation
import Testing

struct BinaryContract: Sendable {
    let path: String
    let method: String
    let mediaType: String
    let perform: @Sendable (Clients) async throws -> BrainzResponse<BinaryPayload>
}
let binaryContracts: [BinaryContract] = [
    .init(path: "1/playlist/\(sampleID)/xspf", method: "GET", mediaType: "application/xspf+xml", perform: { try await $0.lb.playlistXSPF(id: sampleID) }),
    .init(path: "1/art/grid/", method: "POST", mediaType: "image/svg+xml", perform: { try await $0.lb.artGrid(.init(dimension: 3, imageSize: 750, releaseMBIDs: [sampleID])) }),
    .init(path: "1/art/grid-stats/listener/week/3/0/750", method: "GET", mediaType: "image/svg+xml", perform: { try await $0.lb.statisticsArt(user: "listener", range: .week, dimension: 3, layout: 0, imageSize: 750) }),
    .init(path: "1/art/artist-grid/\(sampleID)/3/0/750", method: "GET", mediaType: "image/svg+xml", perform: { try await $0.lb.artistArt(artistID: sampleID, dimension: 3, layout: 0, imageSize: 750) }),
    .init(path: "1/art/custom/listener/week/750", method: "GET", mediaType: "image/svg+xml", perform: { try await $0.lb.customArt(name: "custom", user: "listener", range: .week, imageSize: 750) }),
    .init(path: "1/art/playlist/\(sampleID)/3/0", method: "POST", mediaType: "image/svg+xml", perform: { try await $0.lb.playlistArt(id: sampleID, dimension: 3, layout: 0) }),
    .init(path: "1/art/playlist/\(sampleID)/opengraph/", method: "GET", mediaType: "image/png", perform: { try await $0.lb.playlistOpenGraph(id: sampleID) }),
]

@Suite struct BinaryTests {
    @Test(arguments: binaryContracts) func endpoint(_ contract: BinaryContract) async throws {
        let transport = MockTransport([.response("synthetic binary", 200, ["Content-Type": contract.mediaType])])
        let result = try await contract.perform(Clients(transport))
        #expect(result.value.data == Data("synthetic binary".utf8))
        #expect(result.value.mediaType == contract.mediaType)
        let request = try #require(await transport.requests.first)
        #expect(request.httpMethod == contract.method)
        #expect(request.url?.path(percentEncoded: false) == "/api/" + contract.path)
        #expect(request.value(forHTTPHeaderField: "Accept") == contract.mediaType)
        if contract.path == "1/art/grid/" {
            let data = try #require(request.httpBody)
            let body = try JSONDecoder().decode(JSONValue.self, from: data)
            #expect(body["release_mbids"] == .array([.string(sampleID)]))
            #expect(body["image_size"] == .integer(750))
        }
    }
    @Test func yearArtAndEmptyYearArt() async throws {
        let transport = MockTransport([.response("<svg/>", 200, ["Content-Type": "image/svg+xml"]), .response("", 204)])
        let client = try ListenBrainzClient(configuration: configuration(transport))
        let image = try await client.yearInMusicArt(user: "listener", year: 2025, options: .init(anonymous: true, accentColor: "#aabbcc"))
        #expect(image.value?.mediaType == "image/svg+xml")
        #expect(try await client.yearInMusicArt(user: "listener", year: 2025).value == nil)
        let requests = await transport.requests
        #expect(requests.first?.url?.path == "/api/1/art/year-in-music/2025/listener")
        #expect(requests.first?.url?.absoluteString.contains("%23aabbcc") == true)
    }
    @Test func genreTextRepresentation() async throws {
        let transport = MockTransport([.response("jazz\nrock\n", 200, ["Content-Type": "text/plain"])])
        let client = try MusicBrainzClient(configuration: configuration(transport))
        #expect(try await client.allGenreNames().value == "jazz\nrock\n")
        let request = try #require(await transport.requests.first)
        #expect(request.url?.path == "/api/genre/all"); #expect(request.url?.query == "fmt=txt")
    }
}
