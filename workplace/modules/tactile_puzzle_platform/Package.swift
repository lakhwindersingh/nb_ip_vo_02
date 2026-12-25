// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TactilePlatformiOS",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "TactilePlatformKit", targets: ["TactilePlatformKit"]),
        .library(name: "TactilePlatformUI", targets: ["TactilePlatformUI"]),
    ],
    targets: [
        .target(name: "TactilePlatformKit"),
        .target(name: "TactilePlatformUI", dependencies: ["TactilePlatformKit"]),
        .testTarget(name: "TactilePlatformTests", dependencies: ["TactilePlatformKit", "TactilePlatformUI"]),
    ]
)
