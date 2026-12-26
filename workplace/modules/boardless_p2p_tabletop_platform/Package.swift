// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "RoomBoardiOS",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "RoomBoardKit", targets: ["RoomBoardKit"]),
        .library(name: "RoomBoardUI", targets: ["RoomBoardUI"]),
    ],
    targets: [
        .target(name: "RoomBoardKit", path: "Sources/RoomBoardKit"),
        .target(name: "RoomBoardUI", dependencies: ["RoomBoardKit"], path: "Sources/RoomBoardUI"),
        .testTarget(name: "RoomBoardTests", dependencies: ["RoomBoardKit"], path: "Tests/RoomBoardTests"),
    ]
)
