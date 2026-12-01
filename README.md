slop-o-meter: vibe-coded - this project is completely vibe-coded. it's only public so i can use it through swiftpm; use at your own risk.

# BrainzKit

Swift clients for MusicBrainz, CritiqueBrainz, BookBrainz, and ListenBrainz. Uses Foundation, `async`/`await`, `Codable`, and Swift 6 concurrency, with no external dependencies.

Requires Swift 6.0 or newer. Supports macOS 13, iOS/tvOS 16, watchOS 9, visionOS 1, and Linux.

## Installation

Add this repository as a Swift package dependency, then select the products you need:

```swift
.product(name: "MusicBrainzKit", package: "BrainzKit")
// Or import every client:
.product(name: "BrainzKit", package: "BrainzKit")
```

The available products are `MusicBrainzKit`, `CritiqueBrainzKit`, `BookBrainzKit`, `ListenBrainzKit`, and `BrainzKit`. The umbrella module re-exports the four clients. Individual products also expose their shared configuration and response types.

## Getting started

Identify your application using its own name, version, and real contact URL or email. MusicBrainz and ListenBrainz require identifying User-Agent headers.

```swift
import BrainzKit

let application = try ApplicationIdentity(
    name: "MyMusicApp",
    version: "1.0",
    contact: "https://example.com/contact"
)
let music = try MusicBrainzClient(application: application)
let response = try await music.artist(
    id: "5b11f4ce-a62d-471e-81fc-a69a8278c7da",
    options: .init(includes: [.aliases, .genres, .relationships(to: .url)])
)
print(response.value.name ?? "")
print(response.metadata.status)
```

Every method returns `BrainzResponse<Value>`, containing `value` and HTTP `metadata` (status, lowercase headers, media type, and rate limits). Methods with documented HTTP 204 responses return an optional value. HTTP 404 remains an API error rather than an empty result.

Models live in service namespaces such as `MusicBrainz.Artist`, `BookBrainz.WorkDetail`, and `ListenBrainz.TrackMetadata`. Fields omitted by includes or partial responses are optional. Server vocabulary strings retain unknown values. `PartialDate` preserves year/month/day precision; `HTTPDate` and `ISO8601Timestamp` preserve their original strings and provide optional `Date` conversion. Listen timestamps are integer UTC epoch seconds.

## Search, browse, and reviews

```swift
let page = try await music.search(
    MusicBrainz.Release.self,
    query: "artist:\"Nirvana\" AND status:official",
    page: PageRequest(limit: 25, offset: 0)
)
let releases = try await music.browse(
    MusicBrainz.Release.self,
    by: MusicBrainz.BrowseSource(.artist, id: "5b11f4ce-a62d-471e-81fc-a69a8278c7da"),
    options: .init(includes: [.artistCredits, .media])
)
let books = try BookBrainzClient(application: application)
let authors = try await books.search(query: "Tolkien", type: .author)
let critiques = try CritiqueBrainzClient(application: application)
let reviews = try await critiques.reviews(
    filter: .init(entityID: "3bd76d40-7f0e-36b7-9348-91a33afee20e", entityType: "release_group"),
    page: PageRequest(limit: 25)
)
```

Each call fetches one page. MusicBrainz lookup includes can truncate linked entities; use browse for further results. MusicBrainz may return fewer releases than the requested limit because of its track cap, so advance the offset by the actual number received. `MusicBrainz.Page` keeps the count and offset. BookBrainz search uses `size`/`offset`; its browse endpoints have no documented pagination.

MusicBrainz also supports Disc ID (including CD stub and fuzzy-match result variants), ISRC, ISWC, URL-resource, collection-content, genre-list, and authenticated tag/rating reads. `MusicBrainz.Include(rawValue:)` permits additional documented include values such as `work-level-rels`.

## Authentication

Public reads work without credentials. Pass caller-supplied tokens for protected reads:

```swift
let music = try MusicBrainzClient(application: application, accessToken: musicBrainzToken)
let critiques = try CritiqueBrainzClient(application: application, accessToken: critiqueBrainzToken)
let listens = try ListenBrainzClient(application: application, userToken: listenBrainzToken)
let validation = try await listens.validateToken()
```

MusicBrainz and CritiqueBrainz use OAuth bearer tokens; ListenBrainz uses `Authorization: Token …`. BookBrainz's documented reads need no token. Applications manage login, token refresh, and credential storage. Tokens never appear in generated URLs or library error descriptions. CritiqueBrainz's explicit `applications()` and `tokens()` reads can return secrets; treat those response values accordingly.

## Listening history and scrobbling

```swift
let recent = try await listens.listens(
    user: "example-user",
    query: .init(count: 100, before: 1_780_000_000)
)
let stats = try await listens.statistics(.artists, user: "example-user", query: .init(range: .month))

let track = ListenBrainz.TrackMetadata(
    artistName: "Example Artist",
    trackName: "Example Track",
    releaseName: "Example Album",
    additionalInfo: [
        "duration_ms": .integer(180_000),
        "submission_client": .string(application.name),
        "submission_client_version": .string(application.version)
    ]
)
try await listens.submitPlayingNow(.init(trackMetadata: track))
// Call after the user has actually listened for the required duration:
try await listens.submitListen(.init(listenedAt: Date(), trackMetadata: track))
// For historical data, submit one explicit batch of up to 1,000 completed listens:
try await listens.importListens(savedListens)
```

Playback tracking belongs to the application. Submit a completed listen after half the track or four minutes of listening, whichever is shorter. A playing-now notification is temporary and must be followed by a completed listen to enter history. The distinct input types ensure playing-now submissions omit `listened_at`.

Submissions validate names, timestamps, metadata, and encoded limits. One listen may be at most 10,240 bytes; each request must be smaller than 10,240,000 bytes. Imports are never silently split or automatically retried. There is no playback state machine, persistent queue, or automatic scrobbling of system audio.

For large histories, reuse an existing export instead of repeatedly paging through listens:

```swift
let jobs = try await listens.exports()
if let job = jobs.value.first(where: { $0.status == .completed }) {
    // destination must be a new local file; existing files are never overwritten.
    let archive = try await listens.downloadExport(id: job.exportId, to: destination)
}
```

Exports support listing, status, and streaming ZIP download. Create export jobs through another interface; this package does not queue or delete them, poll automatically, or extract their archives.

ListenBrainz also exposes playlist/JSPF and XSPF reads, feedback and pins, metadata queries, recommendations, social feeds, radio, fresh releases, donors, service status, and art. Read-only POST queries are included. Art returns `BinaryPayload` with its original bytes and media type; no platform UI framework is required.

## Networking and errors

```swift
let configuration = try ClientConfiguration(
    application: application,
    baseURL: URL(string: "https://my-mirror.example/ws/2")!,
    transport: URLSessionTransport(),
    maximumReadRetries: 2
)
let mirroredMusic = try MusicBrainzClient(configuration: configuration)

do {
    _ = try await mirroredMusic.artist(id: "5b11f4ce-a62d-471e-81fc-a69a8278c7da")
} catch BrainzError.api(let status, let message, let metadata) {
    // Inspect status, a redacted server message, and rate-limit metadata.
} catch BrainzError.decoding(let underlying) {
    // Inspect DecodingError and its coding path.
}
```

Default clients share an actor-isolated scheduler keyed by origin. Requests start at least one second apart and respect `Retry-After` and ListenBrainz rate-limit headers. This coordinates clients within one process, not other processes using the same IP. Lower intervals are configurable for mirrors/tests; keep the documented limits for production services.

Safe reads retry at most twice on transient connection errors and HTTP 429/502/503/504, with backoff and server cooldowns. This includes POST endpoints that only query or generate response data. Listen submissions never retry automatically. Cancellation is preserved; other URLSession transport errors propagate unchanged. The default ephemeral session does not store cookies or use stored credentials, strips Authorization across origins on redirects, and rejects HTTPS downgrades.

Inject any `HTTPTransport` for testing or alternate networking. Its `send` method returns bytes and `ResponseMetadata`; its optional `download` implementation returns a temporary file whose ownership transfers to the client. A transport without download support fails explicitly instead of buffering ZIP archives in memory. ListenBrainz base URLs omit `/1`, while the other default bases include their API prefix.

## Development

```sh
swift build
swift test
python3 Scripts/generate_models.py
python3 Scripts/generate_bookbrainz.py
python3 Scripts/update_coverage.py
```

Ordinary tests are offline and use synthetic fixtures. The suite verifies endpoint contracts, model decoding, rate limits, retries, cancellation, exports, and submission boundaries. GitHub Actions runs builds and tests on Linux, macOS, iOS, tvOS, watchOS, and visionOS. The four mobile and wearable jobs compile at the minimum deployment target and run the tests on an installed simulator.

Opt into anonymous, read-only live smoke tests with your application's contact information:

```sh
BRAINZKIT_LIVE_TESTS=1 BRAINZKIT_CONTACT='you@example.com' swift test --filter LiveSmokeTests
```

See [endpoint coverage](Documentation/EndpointCoverage.md) for the operation map, source references, schema corrections, and intentional exclusions.

## License

BrainzKit is dedicated to the public domain under [CC0 1.0 Universal](LICENSE).
