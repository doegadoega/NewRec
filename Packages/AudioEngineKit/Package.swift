// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "AudioEngineKit",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(
            name: "AudioEngineKit",
            targets: ["AudioEngineKit"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "AudioEngineKit",
            dependencies: [],
            path: "Sources/AudioEngineKit"
        )
    ]
)

