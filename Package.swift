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
            url: "https://github.com/RevRag-ai/embed-ios/releases/download/1.1.1-beta.1/RevragInstrumenter.artifactbundle.zip", // url:RevragInstrumenter
            checksum: "6fe7dd938a73c9927c08a733b1a08d4181740a989796d86f4dd8d0d88b656956" // checksum:RevragInstrumenter
        ),
        // The SDK ships compiled (DECISIONS D22): two XCFrameworks attached to each GitHub
        // release. Each release fills in their urls and checksums.
        .binaryTarget(
            name: "RevragEmbed",
            url: "https://github.com/RevRag-ai/embed-ios/releases/download/1.1.1-beta.1/RevragEmbed.xcframework.zip", // url:RevragEmbed
            checksum: "e94d73558d24c1d287fcf56454afc24ee4063954c60157500f1f02c56be30deb" // checksum:RevragEmbed
        ),
        .binaryTarget(
            name: "EmbedCore",
            url: "https://github.com/RevRag-ai/embed-ios/releases/download/1.1.1-beta.1/EmbedCore.xcframework.zip", // url:EmbedCore
            checksum: "1a5ff98153f5911472c50854d678511a10078846ff95a0313e2d8bcdb0ba13d8" // checksum:EmbedCore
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
