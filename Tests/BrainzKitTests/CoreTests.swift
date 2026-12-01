import BrainzKit
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing

@Suite struct CoreTests {
    @Test func encodingAndHeaders() async throws {
        let transport = MockTransport([.response("{}")])
        let http = try BrainzHTTPClient(configuration: configuration(transport), token: "secret")
        let request = try http.request(path: ["user", "Björk?#%"], query:
            [.init(name: "query", value: "+artist:\"AC/DC\" & #日本"), .init(name: "resource", value: "https://a.test/?a=1&b=2"), .init(name: "resource", value: "x+y")])
        #expect(request.httpMethod == "GET")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer secret")
        #expect(request.value(forHTTPHeaderField: "User-Agent") == "BrainzKitTests/1 (https://example.test/contact)")
        let url = try #require(request.url)
        #expect(url.path == "/api/user/Björk?#%")
        let query = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(query[0].value == "+artist:\"AC/DC\" & #日本")
        #expect(query.filter { $0.name == "resource" }.count == 2)
        #expect(url.absoluteString.contains("%2B"))
        #expect(!url.absoluteString.contains("secret"))
    }

    @Test func invalidConfigurationAndMissingAuth() async throws {
        #expect(throws: BrainzError.self) { try ApplicationIdentity(name: "", version: "1", contact: "a") }
        #expect(throws: BrainzError.self) { try ApplicationIdentity(name: "Test", version: "1\r\nInjected: yes", contact: "a") }
        let identity = try ApplicationIdentity(name: "Test", version: "1", contact: "a")
        #expect(throws: BrainzError.self) { try ClientConfiguration(application: identity, baseURL: URL(string: "https://secret@example.test")!) }
        let http = try BrainzHTTPClient(configuration: configuration(MockTransport([])))
        #expect(throws: BrainzError.self) { try http.request(path: ["private"], authenticated: true) }
        for path in [[".."], ["a/b"], [""]] { #expect(throws: BrainzError.self) { try http.request(path: path) } }
    }

    @Test func retryAndRateHeaders() async throws {
        let clock = AdvancingClock()
        let transport = MockTransport([
            .response("{}", 429, ["X-RateLimit-Remaining": "0", "X-RateLimit-Reset-In": "9", "Retry-After": "4"]),
            .response("{}", 503), .response("{}", 200),
        ])
        let http = try BrainzHTTPClient(configuration: configuration(transport, scheduler: RequestScheduler(clock: clock), interval: 1, retries: 2))
        let response = try await http.execute(http.request(path: ["read"]))
        #expect(response.metadata.status == 200)
        #expect(await transport.requests.count == 3)
        #expect(await clock.sleeps == [9, 2])
    }

    @Test func transientNetworkRetryAndPermanentErrors() async throws {
        let clock = AdvancingClock()
        let transport = MockTransport([.failure(.networkConnectionLost), .response("{}")])
        let http = try BrainzHTTPClient(configuration: configuration(transport, scheduler: RequestScheduler(clock: clock), retries: 2))
        _ = try await http.execute(http.request(path: ["read"]))
        #expect(await transport.requests.count == 2)
        #expect(await clock.sleeps == [1])
        let permanent = MockTransport([.failure(.badURL)])
        let client = try BrainzHTTPClient(configuration: configuration(permanent, retries: 2))
        await #expect(throws: URLError.self) { try await client.execute(client.request(path: ["read"])) }
        #expect(await permanent.requests.count == 1)
    }

    @Test func exhaustedRetriesAndCredentialRedaction() async throws {
        let transport = MockTransport([.response("{\"error\":\"bad secret-token\"}", 401)])
        let http = try BrainzHTTPClient(configuration: configuration(transport, retries: 2), token: "secret-token")
        do { _ = try await http.execute(http.request(path: ["read"])); Issue.record("Expected API failure") }
        catch let BrainzError.api(status, message, _) {
            #expect(status == 401); #expect(message == "bad [redacted]")
        }
        #expect(await transport.requests.count == 1)
        let retrying = MockTransport(Array(repeating: .response("{}", 502), count: 3))
        let retryClient = try BrainzHTTPClient(configuration: configuration(retrying, retries: 2))
        await #expect(throws: BrainzError.self) { try await retryClient.execute(retryClient.request(path: ["read"])) }
        #expect(await retrying.requests.count == 3)
    }

    @Test func sharedSchedulerAndCooldown() async throws {
        let clock = AdvancingClock(); let scheduler = RequestScheduler(clock: clock)
        let a = try BrainzHTTPClient(configuration: configuration(MockTransport([.response("{}", 200, ["X-RateLimit-Remaining": "0", "X-RateLimit-Reset-In": "12"])]), scheduler: scheduler, interval: 1))
        let b = try BrainzHTTPClient(configuration: configuration(MockTransport([.response("{}")]), scheduler: scheduler, interval: 1))
        _ = try await a.execute(a.request(path: ["a"]))
        _ = try await b.execute(b.request(path: ["b"]))
        #expect(await clock.sleeps == [12])
        try await scheduler.acquire(origin: "https://other.test:443", interval: 1)
        #expect(await clock.sleeps == [12])
    }

    @Test func concurrentClientsAreThrottled() async throws {
        let transport = MockTransport(Array(repeating: .response("{}"), count: 4))
        let scheduler = RequestScheduler()
        let config = try configuration(transport, scheduler: scheduler, interval: 0.04)
        let a = try BrainzHTTPClient(configuration: config); let b = try BrainzHTTPClient(configuration: config)
        try await withThrowingTaskGroup(of: Void.self) { group in
            for index in 0..<4 { group.addTask { let c = index.isMultiple(of: 2) ? a : b; _ = try await c.execute(c.request(path: ["read"])) } }
            try await group.waitForAll()
        }
        let starts = await transport.starts
        #expect(starts.count == 4)
        for pair in zip(starts, starts.dropFirst()) { #expect(pair.1 - pair.0 >= 0.025) }
    }

    @Test func cancellationWhileWaiting() async throws {
        let transport = MockTransport([.response("{}")])
        let client = try BrainzHTTPClient(configuration: configuration(transport, scheduler: RequestScheduler(), interval: 60))
        _ = try await client.execute(client.request(path: ["first"]))
        let waiting = Task { try await client.execute(client.request(path: ["cancelled"])) }
        try await Task.sleep(nanoseconds: 10_000_000); waiting.cancel()
        await #expect(throws: CancellationError.self) { try await waiting.value }
        #expect(await transport.requests.count == 1)
    }

    @Test func decodingAndNoContent() async throws {
        let transport = MockTransport([.response("", 204), .response("{\"valid\":true}"), .response("{\"valid\":42}")])
        let client = try ListenBrainzClient(configuration: configuration(transport), userToken: "token")
        let similarity = try await client.similarity(user: "a", to: "b")
        #expect(similarity.value == nil); #expect(similarity.metadata.status == 204)
        #expect(try await client.validateToken().value.valid)
        do { _ = try await client.validateToken(); Issue.record("Expected decoding failure") }
        catch BrainzError.decoding(let underlying) { #expect(underlying is DecodingError) }
    }

    @Test func dateAndJSONTypes() throws {
        let partial = try JSONDecoder().decode(PartialDate.self, from: Data("\"1991-09\"".utf8))
        #expect(partial.year == 1991); #expect(partial.month == 9); #expect(partial.day == nil)
        #expect(HTTPDate(rawValue: "Tue, 10 Aug 2010 00:00:00 GMT").date != nil)
        #expect(ISO8601Timestamp(rawValue: "2026-12-01T12:30:40.123456+00:00").date != nil)
        let json = Data("{\"future\":[1,true,null,\"x\"],\"precise\":9007199254740993}".utf8)
        let value = try JSONDecoder().decode(JSONValue.self, from: json)
        #expect(value["precise"] == .integer(9_007_199_254_740_993))
        #expect(try JSONDecoder().decode(JSONValue.self, from: JSONEncoder().encode(value)) == value)
        let status = try JSONDecoder().decode(ListenBrainz.ExportStatus.self, from: Data("\"future_status\"".utf8))
        #expect(status.rawValue == "future_status")
    }

    @Test func retryAfterDateAndResetFallback() throws {
        let now = try #require(HTTPDate(rawValue: "Tue, 10 Aug 2010 00:00:00 GMT").date)
        let rate = RateLimit(headers: ["RETRY-AFTER": "Tue, 10 Aug 2010 00:01:00 GMT", "X-RATELIMIT-REMAINING": "0", "X-RateLimit-Reset": String(now.timeIntervalSince1970 + 80)], now: now)
        #expect(rate.retryAfter == 60); #expect(rate.cooldown(status: 429, now: now) == 80)
        #expect(RateLimit(headers: ["Retry-After": "nan"]).retryAfter == nil)
    }

    @Test func exportsDownloadWithoutOverwriting() async throws {
        let transport = MockTransport([.data(Data([0x50, 0x4b, 3, 4]), 200, ["Content-Type": "application/zip"])])
        let client = try ListenBrainzClient(configuration: configuration(transport), userToken: "token")
        let destination = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".zip")
        defer { try? FileManager.default.removeItem(at: destination) }
        let response = try await client.downloadExport(id: 3, to: destination)
        #expect(response.value == destination); #expect(try Data(contentsOf: destination) == Data([0x50, 0x4b, 3, 4]))
        await #expect(throws: BrainzError.self) { try await client.downloadExport(id: 3, to: destination) }
        #expect(await transport.requests.count == 1)
        let failed = MockTransport([.response("{\"error\":\"not ready\"}", 404, ["Content-Type": "application/json"])])
        let failedClient = try ListenBrainzClient(configuration: configuration(failed), userToken: "token")
        let missing = destination.appendingPathExtension("failed")
        await #expect(throws: BrainzError.self) { try await failedClient.downloadExport(id: 3, to: missing) }
        #expect(!FileManager.default.fileExists(atPath: missing.path))
        #expect(await failed.requests.count == 1)
    }
}
