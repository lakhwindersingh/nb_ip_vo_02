// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SpatialPackingPlatform",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "SpatialPackingKit", targets: ["SpatialPackingKit"]),
        .library(name: "SpatialPackingUI", targets: ["SpatialPackingUI"]),
    ],
    dependencies: [
        .package(path: "../ios_puzzle_platform"),
    ],
    targets: [
        .target(name: "SpatialPackingKit"),
        .target(
            name: "SpatialPackingUI",
            dependencies: [
                "SpatialPackingKit",
                .product(name: "PuzzlePlatformUI", package: "ios_puzzle_platform"),
            ],
        ),
        .testTarget(
            name: "SpatialPackingTests",
            dependencies: ["SpatialPackingKit", "SpatialPackingUI"],
        ),
    ],
)
