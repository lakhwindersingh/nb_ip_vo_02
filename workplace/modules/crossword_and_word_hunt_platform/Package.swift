// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LexiconForgeiOS",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "LexiconKit", targets: ["LexiconKit"]),
        .library(name: "LexiconUI", targets: ["LexiconUI"]),
    ],
    targets: [
        .target(
            name: "LexiconKit",
            resources: [.copy("Resources/LexiconData")]
        ),
        .target(name: "LexiconUI", dependencies: ["LexiconKit"]),
        .testTarget(name: "LexiconTests", dependencies: ["LexiconKit", "LexiconUI"]),
    ]
)
