// swift-tools-version:5.10
import PackageDescription
let package = Package(
    name: "loomthumb",
    platforms: [.macOS(.v14)],
    dependencies: [.package(path: "../../../../../LoomKit")],
    targets: [.executableTarget(name: "loomthumb", dependencies: [.product(name: "LoomKit", package: "LoomKit")])]
)
