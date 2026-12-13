// swift-tools-version: 5.10
// The swift-tools-version declares the minimum version of Swift required to build this package.
// MLS=Movie List, MDT=Movie details,
import Foundation
import PackageDescription

// MARK: - Optional private module (SampleKit)

//
// SampleKit is a private git submodule (git@github.com:quangDecember/SampleKit.git).
// A clone made without submodule access still creates an EMPTY `SampleKit/` directory,
// so probe for the nested manifest rather than the directory itself.
//
// Anchor on #filePath: the manifest's working directory is not guaranteed to be the
// package root. Gating here (not on a `url:` dependency) keeps SampleKit out of
// Package.resolved entirely, so contributors without access get a graph that simply
// omits it instead of a resolution failure.
//
// NOTE: SwiftPM caches compiled manifests. After initialising or removing the
// submodule, run `swift package reset` (Xcode: File > Packages > Reset Package Caches)
// or the previous graph may be reused.
let hasSampleKit = FileManager.default.fileExists(
    atPath: URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .appendingPathComponent("SampleKit/Package.swift")
        .path
)

let sampleKitPackageDependency: [Package.Dependency] =
    hasSampleKit ? [.package(path: "SampleKit")] : []

let sampleKitTargetDependency: [Target.Dependency] =
    hasSampleKit ? [.product(name: "SampleKit", package: "SampleKit")] : []

// MARK: - Swiftfin

//
// The pinned Swiftfin fork includes the iOS client and host APIs as a package. It sets
// this package's iOS minimum: five of its dependencies (SwiftVLC, MPVUI, MediaAccessibilityKit,
// CollectionHStack, CollectionVGrid) require iOS 18, and SwiftPM won't link a product whose
// minimum is above the consumer's.
//
// SwiftfinLib is iOS-only, so the dependency is conditioned on iOS (Mac Catalyst is untested);
// call sites guard their usage with `#if canImport(SwiftfinLib)`.
//
// jellyfin-sdk-swift is already in the graph as a Swiftfin dependency; naming it here only makes
// it importable by `SwiftfinLauncher`, which needs `BaseItemDto` to read the library hit Swiftfin
// returns. The version must stay pinned to whatever Swiftfin pins or resolution fails.
let swiftfinPackageDependency: [Package.Dependency] = [
    .package(url: "https://github.com/quangDecember/Swiftfin", revision: "6cf78d0398b6d352ed7214048b3bd246b31b4d21"),
    .package(url: "https://github.com/jellyfin/jellyfin-sdk-swift.git", exact: "3.1.0"),
]

let swiftfinTargetDependency: [Target.Dependency] = [
    .product(name: "SwiftfinLib", package: "Swiftfin", condition: .when(platforms: [.iOS])),
    .product(name: "JellyfinAPI", package: "jellyfin-sdk-swift", condition: .when(platforms: [.iOS])),
]

let package = Package(
    name: "GlenMovies",
    defaultLocalization: "en",
    platforms: [
        .iOS("18.0"),
        //.macOS(.v11),
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "EverythingClient",
            targets: ["everythingclient"]
        ),
        .library(
            name: "everythingclient",
            targets: ["everythingclient"]
        ),
        // Targets need to be exposed as libraries so Preview works
        .library(
            name: "TMDB",
            targets: ["TMDB"]
        ),
        // Now Playing
        .library(
            name: "TMDB_Feed",
            targets: ["TMDB_Feed"]
        ),
        // Scoped TMDB search — its own root tab, not a feed category
        .library(
            name: "TMDB_Search",
            targets: ["TMDB_Search"]
        ),
        // Discover movies
        .library(
            name: "TMDB_Discover",
            targets: ["TMDB_Discover"]
        ),
        // Profile page
        .library(
            name: "TMDB_Profile",
            targets: ["TMDB_Profile"]
        ),
        .library(
            name: "TMDB_MovieDetail",
            targets: ["TMDB_MovieDetail"]
        ),
        .library(
            name: "PhotoListViewer",
            targets: ["PhotoListViewer"]
        ),
        .library(
            name: "TMDB_Person",
            targets: ["TMDB_Person"]
        ),
        .library(
            name: "SwiftfinLauncher",
            targets: ["SwiftfinLauncher"]
        ),
        .library(name: "Pokedex", targets: ["Pokedex"]),
        // for building purpose
        .library(name: "Pokedex_Pokelist", targets: ["Pokedex_Pokelist"]),
        .library(name: "Pokedex_Detail", targets: ["Pokedex_Detail"]),
        .library(name: "Pokedex_Shared_Backend", targets: ["Pokedex_Shared_Backend"]),
        .library(name: "Plex_Shared_Backend", targets: ["Plex_Shared_Backend"]),
        .library(name: "PlexLauncher", targets: ["PlexLauncher"]),
        .library(name: "PlexIntegration", targets: ["PlexIntegration"]),
        .library(name: "TMDB_TVShowDetail", targets: ["TMDB_TVShowDetail"]),
        .library(name: "Integration_test", targets: ["Integration_test"]),
        .library(name: "RSS_Shared_Backend", targets: ["RSS_Shared_Backend"]),
        .library(name: "Podcast_Player", targets: ["Podcast_Player"]),
        .library(name: "Podcast_Shared_UI", targets: ["Podcast_Shared_UI"]),
        // Apple Podcasts-style library, Up Next queue and Now Playing
        .library(name: "MediaCenter", targets: ["MediaCenter"]),

    ],
    dependencies: [
        .package(url: "https://github.com/Swinject/Swinject.git", from: "2.8.0"),
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", from: "0.58.0"),
        .package(url: "https://github.com/onevcat/Kingfisher.git", from: "8.0.0"),
        .package(url: "https://github.com/nalexn/ViewInspector", from: "0.10.0"),
        .package(
            url: "https://github.com/apollographql/apollo-ios.git",
            .upToNextMajor(from: "1.0.0")
        ),
        .package(url: "https://github.com/ReactiveX/RxSwift.git", from: "6.6.0"),
        .package(url: "https://github.com/SnapKit/SnapKit.git", .upToNextMajor(from: "5.0.1")),
        .package(url: "https://github.com/firebase/firebase-ios-sdk.git", .upToNextMajor(from: "10.4.0")),
    ] + sampleKitPackageDependency + swiftfinPackageDependency,
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "everythingclient",
            dependencies: [
                "TMDB",
                "CoreFeatures",
                .product(name: "FirebaseAnalytics", package: "firebase-ios-sdk"),
            ]
        ),
        .testTarget(
            name: "everythingclientTests",
            dependencies: ["everythingclient"]
        ),

        // MARK: TMDB

        .target(
            name: "TMDB",
            dependencies: [
                "TMDB_Feed",
                "TMDB_Search",
                "TMDB_Discover",
                "TMDB_Profile",
                "TMDB_Shared_UI",
                "TMDB_MovieDetail",
                "TMDB_TVShowDetail",
                "TMDB_Person",
                "PhotoListViewer",
                "SwiftfinLauncher",
                "PlexIntegration",
                "Pokedex",
                "Swinject",
            ] + sampleKitTargetDependency,
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "TMDB_Tests",
            dependencies: ["TMDB", "TMDB_Feed", "CoreFeatures"]
        ),
        .target(
            name: "TMDB_Shared_Backend",
            dependencies: ["Swinject"],
            // Committed placeholder. PreviewSecrets.swift is gitignored and compiled locally / on CI.
            exclude: ["Preview/PreviewSecrets.swift.template"]
        ),
        .target(
            name: "TMDB_Shared_UI",
            dependencies: [
                "TMDB_Shared_Backend",
                "Shared_UI_Support",
                "CoreFeatures",
                .product(name: "Kingfisher", package: "Kingfisher"),
            ],
            resources: [
                .process("Resources"),
            ]
        ),
        .testTarget(
            name: "TMDB_Shared_UI_Tests",
            dependencies: ["TMDB_Shared_UI"]
        ),
        // Detail page
        .target(
            name: "TMDB_MovieDetail",
            dependencies: [
                "TMDB_Shared_UI",
                "PhotoListViewer",
                "Swinject",
                "TMDB_Shared_Backend",
                "SwiftfinLauncher",
                "PlexIntegration",
                "RSS_Shared_Backend",
                "Podcast_Player",
                "Podcast_Shared_UI",
            ],
            resources: [
                .process("Resources"),
            ],
            linkerSettings: [
                .linkedFramework("MusicKit", .when(platforms: [.iOS, .macCatalyst])),
            ]
        ),
        .testTarget(
            name: "TMDB_MovieDetail_Tests",
            dependencies: [
                "TMDB_MovieDetail",
                "Tests_Shared_Helpers",
                "SwiftfinLauncher",
                "PlexIntegration",
                "RSS_Shared_Backend",
                "Podcast_Player",
            ]
        ),
        .testTarget(
            name: "TMDB_TVShowDetail_Tests",
            dependencies: ["TMDB_TVShowDetail", "Tests_Shared_Helpers"]
        ),
        .target(
            name: "TMDB_TVShowDetail",
            dependencies: [
                "CoreFeatures",
                "TMDB_Shared_Backend",
                "TMDB_Shared_UI",
                "Shared_UI_Support",
            ]
        ),
        .testTarget(
            name: "TMDB_Person_Tests",
            dependencies: ["TMDB_Person", "Tests_Shared_Helpers"]
        ),
        .target(
            name: "TMDB_Person",
            dependencies: [
                "TMDB_Shared_Backend",
                "TMDB_Shared_UI",
                "Shared_UI_Support",
                "CoreFeatures",
            ],
            resources: [
                .process("Resources"),
            ]
        ),
        // Movie list
        .target(
            name: "TMDB_Feed",
            dependencies: [
                "TMDB_Shared_UI",
                "TMDB_Shared_Backend",
                "CoreFeatures",
            ],
            resources: [
                .process("Resources"),
            ]
        ),
        .testTarget(
            name: "TMDB_Feed_Tests",
            dependencies: ["TMDB_Feed", "TMDB_Shared_Backend", "ViewInspector", "Tests_Shared_Helpers"],
            resources: [.process("Resources")]
        ),
        // Search - its own root tab, deliberately independent of TMDB_Feed
        .target(
            name: "TMDB_Search",
            dependencies: [
                "TMDB_Shared_UI",
                "TMDB_Shared_Backend",
                "Shared_UI_Support",
            ],
            resources: [
                .process("Resources"),
            ]
        ),
        .testTarget(
            name: "TMDB_Search_Tests",
            dependencies: ["TMDB_Search", "TMDB_Shared_Backend", "ViewInspector", "Tests_Shared_Helpers"]
        ),
        // Discover feed - clean architecture
        .target(
            name: "TMDB_Discover",
            dependencies: [
                "Swinject",
                "TMDB_Shared_UI",
                "TMDB_Shared_Backend",
                "CoreFeatures",
                "Shared_UI_Support",
                .product(name: "SnapKit", package: "SnapKit"),

            ],
            swiftSettings: [.define("DEBUG", .when(configuration: .debug))]
        ),
        .testTarget(
            name: "TMDB_Discover_Tests",
            dependencies: ["TMDB_Discover", "Tests_Shared_Helpers", "ViewInspector"]
        ),

        .target(
            name: "TMDB_Profile",
            dependencies: [
                "TMDB_Shared_Backend",
                "Swinject",
                "Kingfisher",
                "Shared_UI_Support",
                "TMDB_Shared_UI",
                .product(name: "RxSwift", package: "RxSwift"),
                .product(name: "RxCocoa", package: "RxSwift"),
            ]
        ),

        .testTarget(
            name: "TMDB_Profile_Tests",
            dependencies: ["TMDB_Profile", "Tests_Shared_Helpers"]
        ),

        .testTarget(
            name: "TMDB_Shared_Backend_Tests",
            dependencies: ["TMDB_Shared_Backend"],
            resources: [.process("Resources")] // needed for Bundle.module
        ),

        // MARK: Plex

        .target(name: "Plex_Shared_Backend"),
        .testTarget(name: "Plex_Shared_Backend_Tests", dependencies: ["Plex_Shared_Backend"]),
        .target(name: "PlexLauncher", dependencies: ["Plex_Shared_Backend"]),
        .testTarget(name: "PlexLauncher_Tests", dependencies: ["PlexLauncher"]),
        .target(
            name: "PlexIntegration",
            dependencies: ["PlexLauncher", "Plex_Shared_Backend"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "PlexIntegration_Tests", dependencies: ["PlexIntegration"]),

        // MARK: Podcast

        .target(name: "RSS_Shared_Backend"),
        .testTarget(
            name: "RSS_Shared_Backend_Tests",
            dependencies: ["RSS_Shared_Backend"],
            resources: [.process("Resources")]
        ),
        .target(name: "Podcast_Player", dependencies: ["RSS_Shared_Backend"]),
        .testTarget(name: "Podcast_Player_Tests", dependencies: ["Podcast_Player", "RSS_Shared_Backend"]),
        .target(
            name: "Podcast_Shared_UI",
            dependencies: ["Podcast_Player", "RSS_Shared_Backend"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "Podcast_Shared_UI_Tests", dependencies: ["Podcast_Shared_UI", "Podcast_Player", "RSS_Shared_Backend"]),

        // MARK: Media Center

        .target(
            name: "MediaCenter",
            dependencies: ["Podcast_Shared_UI", "Podcast_Player", "RSS_Shared_Backend"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "MediaCenter_Tests", dependencies: ["MediaCenter", "Podcast_Player", "RSS_Shared_Backend"]),

        // MARK: Pokedex

        .target(
            name: "Pokedex",
            dependencies: [
                "Pokedex_Pokelist",
                "Pokedex_Detail",
                "Pokedex_Shared_Backend",
            ]
        ),
        .target(
            name: "Pokedex_Pokelist",
            dependencies: [
                "Kingfisher",
                "Pokedex_Shared_Backend",
                "Shared_UI_Support",
            ]
        ),
        .target(
            name: "Pokedex_Detail",
            dependencies: [
                "Kingfisher",
                "Pokedex_Shared_Backend",
                .product(name: "RxSwift", package: "RxSwift"),
                .product(name: "RxCocoa", package: "RxSwift"),
                .product(name: "SnapKit", package: "SnapKit"),
                "Shared_UI_Support",
                "CoreFeatures",
            ]
        ),
        .target(
            name: "Pokedex_Shared_Backend",
            dependencies: [
                .product(name: "Apollo", package: "apollo-ios"),
            ]
        ),

        // MARK: Common

        .target(
            name: "Tests_Shared_Helpers",
            dependencies: ["TMDB_Shared_Backend"],
            path: "Tests/Tests_Shared_Helpers"
        ),
        .target(
            name: "Shared_UI_Support",
            dependencies: [
                .product(name: "SnapKit", package: "SnapKit"),
                .product(name: "Kingfisher", package: "Kingfisher"),
            ],
            resources: [.process("Resources")]
        ),
        .target(
            name: "CoreFeatures"
        ),

        .target(
            name: "PhotoListViewer",
            dependencies: [
                "TMDB_Shared_UI",
                "TMDB_Shared_Backend",
            ]
        ),

        // MARK: Swiftfin

        .target(
            name: "SwiftfinLauncher",
            dependencies: swiftfinTargetDependency,
            exclude: ["README.md", "Upstream"],
            resources: [.process("Resources")],
            swiftSettings: [.define("SWIFTFIN_LAUNCHER_BRIDGE")]
        ),
        .testTarget(name: "SwiftfinLauncher_Tests", dependencies: ["SwiftfinLauncher"]),

        // MARK: Integration Tests

        .target(
            name: "Integration_test",
            dependencies: [
                "everythingclient",
                "TMDB",
                "Pokedex",
                "TMDB_Feed",
                "TMDB_Search",
                "TMDB_Discover",
                "TMDB_Profile",
                "TMDB_MovieDetail",
                "TMDB_TVShowDetail",
                "TMDB_Person",
                "PhotoListViewer",
                "SwiftfinLauncher",
                "PlexIntegration",
                "Pokedex_Pokelist",
                "Pokedex_Detail",
                "Pokedex_Shared_Backend",
                "TMDB_Shared_Backend",
                "TMDB_Shared_UI",
                "Shared_UI_Support",
                "CoreFeatures",
                "Swinject",
            ]
        ),
    ]
)
for target in package.targets {
  target.swiftSettings = target.swiftSettings ?? []
  target.swiftSettings?.append(
    .enableExperimentalFeature("StrictConcurrency")
  )

  target.linkerSettings = target.linkerSettings ?? []
  target.linkerSettings?.append(
    .unsafeFlags([
      "-Xlinker", "-ObjC",
    ])
  )
}
