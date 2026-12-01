// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RevragEmbed",
    platforms: [
        .iOS(.v16),
        .macOS(.v14) // Build host for the SwiftPM plugin.
    ],
    products: [
        .plugin(name: "RevragSwiftUI", targets: ["RevragSwiftUI"]),
        // The compiled SDK plus the target that brings in what it links against.
        .library(
            name: "RevragEmbed",
            targets: ["RevragEmbed", "RevragEmbedDependencies"]
        )
    ],
    dependencies: [
        // LiveKit iOS SDK for real-time voice. Exact pin: the SDK ships compiled and must
        // run against the LiveKit it was built with (DECISIONS D22).
        .package(
            url: "https://github.com/livekit/client-sdk-swift.git",
            exact: "2.17.0"
        ),
        // Lottie — animated avatar support
        .package(
            url: "https://github.com/airbnb/lottie-spm.git",
            from: "4.6.1"
        )
    ],
    targets: [
        .plugin(name: "RevragSwiftUI", capability: .buildTool(), dependencies: ["RevragInstrumenter"]),
        .binaryTarget(
            name: "RevragInstrumenter",
            url: "https://github.com/RevRag-ai/embed-ios/releases/download/1.1.0/RevragInstrumenter.artifactbundle.zip", // url:RevragInstrumenter
            checksum: "54dacbbf0a82584a6941d05b8a082c479abab8b36d03c2d5a2d17cbf509f03bf" // checksum:RevragInstrumenter
        ),
        // The SDK ships compiled (DECISIONS D22): two XCFrameworks attached to each GitHub
        // release. Each release fills in their urls and checksums.
        .binaryTarget(
            name: "RevragEmbed",
            url: "https://github.com/RevRag-ai/embed-ios/releases/download/1.1.0/RevragEmbed.xcframework.zip", // url:RevragEmbed
            checksum: "dcd7ac53de874b31a1b25aaa57a22057a47f43e1e15c70cee30d1b42897f9d4f" // checksum:RevragEmbed
        ),
        .binaryTarget(
            name: "EmbedCore",
            url: "https://github.com/RevRag-ai/embed-ios/releases/download/1.1.0/EmbedCore.xcframework.zip", // url:EmbedCore
            checksum: "5d5bc898b273eb663c3d8f6e2cafb261eb10936a34c3a2aa33c57759e1ab4659" // checksum:EmbedCore
        ),
        // A binary target can't declare dependencies, so this empty target carries them:
        // the customer's app links RevragEmbed against these. Keep the list the same as
        // RevragEmbed's dependencies in packages/ios/Package.swift (publish-ios.sh checks it).
        .target(
            name: "RevragEmbedDependencies",
            dependencies: [
                "EmbedCore",
                .product(name: "LiveKit", package: "client-sdk-swift"),
                .product(name: "Lottie", package: "lottie-spm")
            ],
            path: "Sources/RevragEmbedDependencies"
        )
    ]
)
