// swift-tools-version:5.10
import PackageDescription

// One target for each tradition. Adding a tradition adds its target and its
// tests here and one line to Registry/Packs.swift, and changes nothing else.
// Adding a story, a hidden detail or a recording changes neither: they are found by folder.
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
                resources: [.copy("Stories"), .copy("Motifs"), .copy("Details"), .copy("Narration")]),
        .testTarget(name: "GreekPackTests", dependencies: ["GreekPack", "Packs", "PreviewKit", "LoomKit"], path: "Greek/Tests"),
        .target(name: "JapanesePack", dependencies: ["LoomKit"], path: "Japanese", exclude: ["README.md", "Tests"], sources: ["Sources"],
                resources: [.copy("Stories"), .copy("Motifs"), .copy("Details"), .copy("Narration")]),
        .testTarget(name: "JapanesePackTests", dependencies: ["JapanesePack", "LoomKit"], path: "Japanese/Tests"),
        .target(name: "NorsePack", dependencies: ["LoomKit"], path: "Norse", exclude: ["README.md", "Tests"], sources: ["Sources"],
                resources: [.copy("Stories"), .copy("Motifs"), .copy("Details"), .copy("Narration")]),
        .testTarget(name: "NorsePackTests", dependencies: ["NorsePack", "LoomKit"], path: "Norse/Tests"),

        .target(name: "Packs", dependencies: ["LoomKit", "GreekPack", "JapanesePack", "NorsePack"], path: "Registry"),
        // The rules every pack, story and recording must keep.
        .testTarget(name: "PackChecks", dependencies: ["LoomKit", "Packs", "PreviewKit"], path: "Checks"),

        .target(name: "PreviewKit", dependencies: ["LoomKit"], path: "Tools/PreviewKit"),
        .executableTarget(name: "loom-preview", dependencies: ["LoomKit", "Packs", "PreviewKit"], path: "Tools/loom-preview"),
    ]
)
