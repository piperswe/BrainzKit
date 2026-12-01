// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BrainzKit",
    platforms: [
        .macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v9), .visionOS(.v1),
    ],
    products: [
        .library(name: "BrainzKit", targets: ["BrainzKit"]),
        .library(name: "MusicBrainzKit", targets: ["MusicBrainzKit"]),
        .library(name: "CritiqueBrainzKit", targets: ["CritiqueBrainzKit"]),
        .library(name: "BookBrainzKit", targets: ["BookBrainzKit"]),
        .library(name: "ListenBrainzKit", targets: ["ListenBrainzKit"]),
    ],
    targets: [
        .target(name: "BrainzKitCore"),
        .target(name: "MusicBrainzKit", dependencies: ["BrainzKitCore"]),
        .target(name: "CritiqueBrainzKit", dependencies: ["BrainzKitCore"]),
        .target(name: "BookBrainzKit", dependencies: ["BrainzKitCore"]),
        .target(name: "ListenBrainzKit", dependencies: ["BrainzKitCore"]),
        .target(name: "BrainzKit", dependencies: [
            "MusicBrainzKit", "CritiqueBrainzKit", "BookBrainzKit", "ListenBrainzKit",
        ]),
        .testTarget(name: "BrainzKitTests", dependencies: ["BrainzKit"], resources: [.copy("Fixtures")]),
    ]
)
