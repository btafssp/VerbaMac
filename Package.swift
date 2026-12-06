// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VerbaMac",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "VerbaMac", targets: ["VerbaMac"])
    ],
    targets: [
        .executableTarget(
            name: "VerbaMac",
            path: "Sources/VerbaMac",
            exclude: [],
            sources: nil,
            resources: [
                .copy("Resources/Lexicon"),
                .copy("Resources/WORDS")
            ],
            linkerSettings: [
                .linkedFramework("SwiftUI"),
                .linkedFramework("AppKit"),
                .linkedFramework("WebKit"),
                // Same static libzstd the Xcode project force-loads (cd04d9b).
                .unsafeFlags(["-Xlinker", "-force_load", "-Xlinker", "ThirdParty/zstd/libzstd.a"])
            ]
        ),
        .testTarget(
            name: "VerbaMacTests",
            dependencies: ["VerbaMac"],
            path: "Tests/VerbaMacTests",
            resources: [.copy("Fixtures")]
        )
    ]
)
