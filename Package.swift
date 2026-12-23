// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Tilo",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "TiloCore"),
        .executableTarget(name: "Tilo", dependencies: ["TiloCore"]),
        .testTarget(name: "TiloCoreTests", dependencies: ["TiloCore"]),
    ]
)
