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
            url: "https://github.com/RevRag-ai/embed-ios/releases/download/1.0.0/RevragInstrumenter.artifactbundle.zip", // url:RevragInstrumenter
            checksum: "41b8fd8cb91152881909632bfd127dc366660048db4a166dced8ff68df6182f2" // checksum:RevragInstrumenter
        ),
        // The SDK ships compiled (DECISIONS D22): two XCFrameworks attached to each GitHub
        // release. Each release fills in their urls and checksums.
        .binaryTarget(
            name: "RevragEmbed",
            url: "https://github.com/RevRag-ai/embed-ios/releases/download/1.0.0/RevragEmbed.xcframework.zip", // url:RevragEmbed
            checksum: "70908e931f5a867984d03b60b7a3b23039e2dd78d6ac9eb803cc1ba226067663" // checksum:RevragEmbed
        ),
        .binaryTarget(
            name: "EmbedCore",
            url: "https://github.com/RevRag-ai/embed-ios/releases/download/1.0.0/EmbedCore.xcframework.zip", // url:EmbedCore
            checksum: "dc68fc5761f94346dc19d89985e9a2797d47c9164f03f29c2fc89e2bfd48de23" // checksum:EmbedCore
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
