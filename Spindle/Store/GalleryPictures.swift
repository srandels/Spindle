import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers
import LoomKit

/// The Gallery's pictures of raised thread: made the first time a cell is seen,
/// then kept as files in the system's cache folder, with a few in memory. They
/// are no part of a saved tapestry, and can always be made again.
actor GalleryPictures {
    struct Key: Hashable, Sendable {
        let id: UUID
        let layout: LoomKit.Layout
        /// How many picks the picture shows, from where the cloth begins.
        let picks: Int
        /// The cell's width. A short frieze is narrower than its cell.
        let pixelWidth: Int
    }

    typealias Maker = @Sendable (Cloth, Key, UInt64, Palette) -> CGImage?

    /// Put up by one whenever the relief's look changes, so that old pictures are made again.
    static let version = 1
    private static let mostAtOnce = 2

    static let shared = GalleryPictures(folder: URL.cachesDirectory.appendingPathComponent("GalleryPictures", isDirectory: true), make: relief)

    nonisolated let held = NSCache<NSString, CGImage>()
    private let folder: URL
    private let make: Maker
    private var making = 0
    private var waiting: [CheckedContinuation<Void, Never>] = []

    init(folder: URL, memory: Int = 40 << 20, make: @escaping Maker) {
        self.folder = folder
        self.make = make
        held.totalCostLimit = memory
    }

    /// From memory, or the folder, or made now. Nil if cancelled, or if the cloth cannot be read.
    func picture(for key: Key, seed: UInt64, palette: Palette, cloth: @escaping @Sendable () throws -> Cloth) async -> CGImage? {
        if let picture = kept(key) { return picture }
        await takeTurn()
        defer { endTurn() }
        guard !Task.isCancelled else { return nil }
        // It may have been made while this one waited.
        if let picture = kept(key) { return picture }
        let make = make
        let work = Task.detached(priority: .utility) { () -> CGImage? in
            guard !Task.isCancelled, let cloth = try? cloth(), !Task.isCancelled else { return nil }
            return make(cloth, key, seed, palette)
        }
        let made = await withTaskCancellationHandler { await work.value } onCancel: { work.cancel() }
        guard let made, !Task.isCancelled else { return nil }
        write(made, key)
        hold(made, key)
        return made
    }

    func forget(_ id: UUID) {
        for name in names(of: id) {
            held.removeObject(forKey: name as NSString)
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
        }
    }

    static func cost(_ image: CGImage) -> Int { image.bytesPerRow * image.height }

    /// The beginning of a cloth as raised thread, to fit a Gallery cell.
    static let relief: Maker = { cloth, key, seed, palette in
        let across = key.layout == .hanging ? CGFloat(key.pixelWidth) : CGFloat(key.pixelWidth) / GalleryLayout.friezeAspect
        let relief = Relief(layout: key.layout, seed: seed, palette: palette, firelight: false, pixelsPerThread: across / CGFloat(key.layout.across))
        return relief.image(picks: cloth.firstPick..<(cloth.firstPick + key.picks), cloth: cloth)
    }

    // MARK: Two at a time

    private func takeTurn() async {
        if making < GalleryPictures.mostAtOnce { making += 1; return }
        await withCheckedContinuation { waiting.append($0) }
    }

    /// The turn passes straight to whoever has waited longest.
    private func endTurn() {
        if waiting.isEmpty { making -= 1 } else { waiting.removeFirst().resume() }
    }

    // MARK: Keeping

    private static func name(_ key: Key) -> String {
        "\(key.id.uuidString)-\(key.layout.rawValue)-\(key.picks)-\(key.pixelWidth)-v\(version).jpg"
    }

    private func names(of id: UUID) -> [String] {
        ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []).filter { $0.hasPrefix(id.uuidString) }
    }

    private func hold(_ image: CGImage, _ key: Key) {
        held.setObject(image, forKey: GalleryPictures.name(key) as NSString, cost: GalleryPictures.cost(image))
    }

    private func kept(_ key: Key) -> CGImage? {
        let name = GalleryPictures.name(key)
        if let image = held.object(forKey: name as NSString) { return image }
        // Unpacked here and now, not when it is first drawn on the main thread.
        let options = [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceShouldCacheImmediately: true] as CFDictionary
        guard let source = CGImageSourceCreateWithURL(folder.appendingPathComponent(name) as CFURL, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options) else { return nil }
        hold(image, key)
        return image
    }

    private func write(_ image: CGImage, _ key: Key) {
        guard let data = ClothImage.jpeg(image, quality: 0.85) else { return }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        // Pictures from when less was woven, or it hung the other way, or thread looked different.
        let start = "\(key.id.uuidString)-\(key.layout.rawValue)-\(key.picks)-", end = "-v\(GalleryPictures.version).jpg"
        for name in names(of: key.id) where !(name.hasPrefix(start) && name.hasSuffix(end)) {
            held.removeObject(forKey: name as NSString)
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
        }
        try? data.write(to: folder.appendingPathComponent(GalleryPictures.name(key)), options: .atomic)
    }
}
