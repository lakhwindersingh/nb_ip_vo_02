// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "IndianCardiOS",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "IndianCardKit", targets: ["IndianCardKit"]),
        .library(name: "IndianCardUI", targets: ["IndianCardUI"]),
    ],
    targets: [
        .target(name: "IndianCardKit", path: "Sources/IndianCardKit"),
        .target(name: "IndianCardUI", dependencies: ["IndianCardKit"], path: "Sources/IndianCardUI"),
        .testTarget(name: "IndianCardTests", dependencies: ["IndianCardKit"], path: "Tests/IndianCardTests"),
    ]
)
