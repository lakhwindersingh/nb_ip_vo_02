// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PuzzlePlatformiOS",
    platforms: [
        .iOS(.v18),
        .macOS(.v15),
    ],
    products: [
        .library(name: "SiriFoundationKit", targets: ["SiriFoundationKit"]),
        .library(name: "PuzzlePlatformKit", targets: ["PuzzlePlatformKit"]),
        .library(name: "PuzzlePlatformUI", targets: ["PuzzlePlatformUI"]),
    ],
    targets: [
        .target(
            name: "SiriFoundationKit",
            path: "Sources/SiriFoundationKit"
        ),
        .target(
            name: "PuzzlePlatformKit",
            dependencies: ["SiriFoundationKit"],
            path: "Sources/PuzzlePlatformKit"
        ),
        .target(
            name: "PuzzlePlatformUI",
            dependencies: ["PuzzlePlatformKit", "SiriFoundationKit"],
            path: "Sources/PuzzlePlatformUI"
        ),
        .testTarget(
            name: "PuzzlePlatformTests",
            dependencies: ["SiriFoundationKit", "PuzzlePlatformKit", "PuzzlePlatformUI"],
            path: "Tests/PuzzlePlatformTests"
        ),
    ]
)
