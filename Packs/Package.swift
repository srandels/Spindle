// swift-tools-version:5.10
import PackageDescription

// One target for each tradition. Adding a tradition adds its target and its
// tests here and one line to Registry/Packs.swift, and changes nothing else.
// Adding a story or a recording changes neither: they are found by folder.
let package = Package(
    name: "Packs",
    platforms: [.iOS("18.0"), .macOS(.v14)],
    products: [
        .library(name: "Packs", targets: ["Packs"]),
        .library(name: "GreekPack", targets: ["GreekPack"]),
    ],
    dependencies: [
        .package(path: "../LoomKit"),
    ],
    targets: [
        .target(name: "GreekPack", dependencies: ["LoomKit"], path: "Greek", exclude: ["README.md", "Tests"], sources: ["Sources"],
                resources: [.copy("Stories"), .copy("Motifs"), .copy("Narration")]),
        .testTarget(name: "GreekPackTests", dependencies: ["GreekPack", "Packs", "LoomKit"], path: "Greek/Tests"),

        .target(name: "Packs", dependencies: ["LoomKit", "GreekPack"], path: "Registry"),
        .executableTarget(name: "loom-preview", dependencies: ["LoomKit", "Packs"], path: "Tools/loom-preview"),
    ]
)
