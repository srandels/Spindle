// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "LoomKit",
    platforms: [.iOS("18.0"), .macOS(.v14)],
    products: [
        .library(name: "LoomKit", targets: ["LoomKit"])
    ],
    targets: [
        .target(name: "LoomKit", resources: [.copy("Resources")]),
        .executableTarget(name: "loom-preview", dependencies: ["LoomKit"]),
        .testTarget(name: "LoomKitTests", dependencies: ["LoomKit"])
    ]
)
