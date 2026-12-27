// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MazeGamesiOS",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "MazeGamesKit", targets: ["MazeGamesKit"]),
        .library(name: "MazeGamesUI", targets: ["MazeGamesUI"]),
    ],
    targets: [
        .target(name: "MazeGamesKit"),
        .target(name: "MazeGamesUI", dependencies: ["MazeGamesKit"]),
        .testTarget(name: "MazeGamesTests", dependencies: ["MazeGamesKit", "MazeGamesUI"]),
    ]
)
