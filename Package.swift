// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RevragEmbed",
    platforms: [
        .iOS(.v16)
    ],
    products: [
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
        // The SDK ships compiled (DECISIONS D22): two XCFrameworks attached to each GitHub
        // release. Each release fills in their urls and checksums.
        .binaryTarget(
            name: "RevragEmbed",
            url: "https://github.com/RevRag-ai/embed-ios/releases/download/1.0.0-beta.2/RevragEmbed.xcframework.zip", // url:RevragEmbed
            checksum: "f7b6579564c81bf8a50b4777053536243bb172f7472189ea656f6a1e6091ebc1" // checksum:RevragEmbed
        ),
        .binaryTarget(
            name: "EmbedCore",
            url: "https://github.com/RevRag-ai/embed-ios/releases/download/1.0.0-beta.2/EmbedCore.xcframework.zip", // url:EmbedCore
            checksum: "a89f2702e2980608393add370cbd77ac9927e6a0610bec31d4201b4f95f022d0" // checksum:EmbedCore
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
