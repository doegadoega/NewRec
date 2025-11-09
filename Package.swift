// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "NewRec",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(
            name: "AudioEngineKit",
            targets: ["AudioEngineKit"]
        ),
        .library(
            name: "TranscriptionKit",
            targets: ["TranscriptionKit"]
        ),
        .library(
            name: "MonetizationKit",
            targets: ["MonetizationKit"]
        ),
        .library(
            name: "WaveformKit",
            targets: ["WaveformKit"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "AudioEngineKit",
            dependencies: [],
            path: "Packages/AudioEngineKit/Sources"
        ),
        .target(
            name: "TranscriptionKit",
            dependencies: [],
            path: "Packages/TranscriptionKit/Sources"
        ),
        .target(
            name: "MonetizationKit",
            dependencies: [],
            path: "Packages/MonetizationKit/Sources"
        ),
        .target(
            name: "WaveformKit",
            dependencies: [],
            path: "Packages/WaveformKit/Sources"
        ),
    ]
)

