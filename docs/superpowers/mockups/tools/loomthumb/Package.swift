// swift-tools-version:5.10
import PackageDescription
let package = Package(
    name: "loomthumb",
    platforms: [.macOS(.v14)],
    dependencies: [.package(path: "../../../../../LoomKit"), .package(path: "../../../../../Packs")],
    targets: [.executableTarget(name: "loomthumb", dependencies: ["LoomKit", "Packs"])]
)
