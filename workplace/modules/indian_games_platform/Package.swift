// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "IndianGamesiOS",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "IndianGamesKit", targets: ["IndianGamesKit"]),
        .library(name: "IndianGamesUI", targets: ["IndianGamesUI"]),
    ],
    targets: [
        .target(name: "IndianGamesKit"),
        .target(name: "IndianGamesUI", dependencies: ["IndianGamesKit"]),
        .testTarget(name: "IndianGamesTests", dependencies: ["IndianGamesKit", "IndianGamesUI"]),
    ]
)
