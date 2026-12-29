// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FlashCards",
    platforms: [.macOS(.v14), .iOS(.v17)],
    targets: [
        .target(name: "Core", path: "Core"),
        .executableTarget(name: "Play", dependencies: ["Core"], path: "Play"),
        .testTarget(name: "Tests", dependencies: ["Core"], path: "Tests"),
    ]
)
