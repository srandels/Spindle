import Compression
import CoreTransferable
import Foundation
import SwiftData
import UniformTypeIdentifiers
import LoomKit

extension UTType {
    /// A tapestry given away. Said in `project.yml` too; it is in files people
    /// hold, so it never changes.
    static let tapestry = UTType(exportedAs: "app.spindle.tapestry", conformingTo: .data)
}

/// A copy of a finished tapestry to hand to somebody: the threads themselves,
/// so that it opens the same in any later version. What is in the file, and
/// what is not, is in docs/superpowers/specs/2026-12-15-give-a-copy-design.md.
struct GivenCloth: Equatable, Sendable {
    struct Unreadable: Error {}

    let title: String
    let storyID: String
    let styleID: String
    /// The day alone: year, month and day.
    let woven: DateComponents
    let seed: UInt64
    let layout: LoomKit.Layout
    /// Its own colours, for an app without its tradition.
    let palette: Palette
    let cloth: Cloth

    /// Nil for a cloth with more of its story to come, and for one that cannot be read.
    init?(_ saved: SavedTapestry, palette: Palette) {
        guard saved.isFinished, let cloth = try? saved.cloth(), cloth.endPick > cloth.firstPick else { return nil }
        title = GivenCloth.oneLine(saved.title)
        storyID = saved.storyID
        styleID = saved.styleID
        let day = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: saved.wovenOn ?? saved.date)
        woven = DateComponents(year: day.year, month: day.month, day: day.day)
        seed = saved.clothSeed
        layout = saved.clothLayout
        self.palette = palette
        self.cloth = cloth
    }

    // MARK: The file

    private struct File: Codable {
        var format: Int
        var title, story, style, woven, seed, layout: String
        var day, firelight: [String]
        var threads: String
    }

    static let largestFile = 8_000_000
    /// An hour and more of the endless loom, unsqueezed.
    private static let largestCloth = 4_000_000

    func file() throws -> Data {
        guard let threads = GivenCloth.squeeze(cloth.encoded()) else { throw Unreadable() }
        func hex(_ colours: [UInt32]) -> [String] { colours.map { String(format: "%06X", $0) } }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(File(format: 1, title: title, story: storyID, style: styleID,
                                       woven: String(format: "%04d-%02d-%02d", woven.year ?? 0, woven.month ?? 0, woven.day ?? 0),
                                       seed: String(seed, radix: 16), layout: layout.rawValue,
                                       day: hex(palette.day), firelight: hex(palette.firelight), threads: threads.base64EncodedString()))
    }

    /// Reads a file that may have come from anybody: all of it holds together, or it is not a cloth.
    init(file: Data) throws {
        guard file.count <= GivenCloth.largestFile else { throw Unreadable() }
        let f = try JSONDecoder().decode(File.self, from: file)
        func colours(_ hex: [String]) throws -> [UInt32] {
            try hex.map { text in
                guard text.count == 6, let value = UInt32(text, radix: 16) else { throw Unreadable() }
                return value
            }
        }
        guard f.format == 1, let seed = UInt64(f.seed, radix: 16), let layout = LoomKit.Layout(rawValue: f.layout),
              let woven = GivenCloth.day(f.woven), f.story.count <= 200, f.style.count <= 200,
              let squeezed = Data(base64Encoded: f.threads), let threads = GivenCloth.unsqueeze(squeezed)
        else { throw Unreadable() }
        let cloth = try Cloth(decoding: threads)
        guard cloth.across == layout.across, cloth.endPick > cloth.firstPick else { throw Unreadable() }
        title = GivenCloth.oneLine(f.title)
        storyID = f.story
        styleID = f.style
        self.woven = woven
        self.seed = seed
        self.layout = layout
        palette = try Palette(day: colours(f.day), firelight: colours(f.firelight))
        self.cloth = cloth
    }

    /// Reads the file at an address the system has handed over, and clears away the copy it made for us.
    static func open(_ url: URL) throws -> GivenCloth {
        let held = url.startAccessingSecurityScopedResource()
        defer {
            if held { url.stopAccessingSecurityScopedResource() }
            if url.deletingLastPathComponent().lastPathComponent == "Inbox" { try? FileManager.default.removeItem(at: url) }
        }
        let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? .max
        guard size <= largestFile else { throw Unreadable() }
        return try GivenCloth(file: Data(contentsOf: url))
    }

    static func squeeze(_ data: Data) -> Data? {
        try? (data as NSData).compressed(using: .zlib) as Data
    }

    /// Nil if there is more inside than any cloth needs, however small it came.
    private static func unsqueeze(_ data: Data) -> Data? {
        guard !data.isEmpty else { return nil }
        var out = Data(count: largestCloth + 1)
        let count = out.withUnsafeMutableBytes { to in
            data.withUnsafeBytes { from in
                compression_decode_buffer(to.bindMemory(to: UInt8.self).baseAddress!, to.count,
                                          from.bindMemory(to: UInt8.self).baseAddress!, from.count, nil, COMPRESSION_ZLIB)
            }
        }
        guard count > 0, count <= largestCloth else { return nil }
        return out.prefix(count)
    }

    private static func day(_ text: String) -> DateComponents? {
        let parts = text.split(separator: "-", omittingEmptySubsequences: false).map { Int($0) }
        guard parts.count == 3, let year = parts[0], let month = parts[1], let day = parts[2], (2000...9999).contains(year) else { return nil }
        let components = DateComponents(year: year, month: month, day: day)
        return components.isValidDate(in: Calendar(identifier: .gregorian)) ? components : nil
    }

    /// A title as one short line, with nothing in it that turns the writing round.
    private static func oneLine(_ text: String) -> String {
        let plain = text.components(separatedBy: .whitespacesAndNewlines).joined(separator: " ").unicodeScalars
            .filter { !CharacterSet.controlCharacters.contains($0) }
        return String(String(String.UnicodeScalarView(plain)).prefix(80)).trimmingCharacters(in: .whitespaces)
    }

    // MARK: Keeping

    /// The same cloth in the Gallery, if it is there.
    func alreadyKept(in context: ModelContext) -> SavedTapestry? {
        let bits = Int64(bitPattern: seed), story = storyID
        let found = (try? context.fetch(FetchDescriptor<SavedTapestry>(predicate: #Predicate { $0.seed == bits && $0.storyID == story }))) ?? []
        return found.first { $0.isFinished && (try? $0.cloth()) == cloth }
    }

    /// What the file is called when it is handed over.
    var fileName: String {
        let safe = title.components(separatedBy: CharacterSet(charactersIn: "/\\:*?\"<>|.")).joined()
        return safe.isEmpty ? "Tapestry" : safe
    }
}

extension GivenCloth: Transferable {
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .tapestry) { given in
            SentTransferredFile(try GivenCloth.write(given.file(), named: given.fileName, as: "tapestry"))
        }
    }

    /// A file to hand over, in a folder of its own that the system clears.
    static func write(_ data: Data, named name: String, as ending: String) throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(name).appendingPathExtension(ending)
        try data.write(to: url)
        return url
    }
}

/// The same cloth as a picture, made only when somebody is there to be given it.
struct GivenPicture: Transferable, Sendable {
    let given: GivenCloth
    let firelight: Bool

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .jpeg) { picture in
            SentTransferredFile(try GivenCloth.write(picture.data(), named: picture.given.fileName, as: "jpg"))
        }
    }

    func data() throws -> Data {
        guard let image = ClothPicture.make(cloth: given.cloth, layout: given.layout, seed: given.seed, palette: given.palette, firelight: firelight),
              let jpeg = ClothImage.jpeg(image, quality: 0.9) else { throw GivenCloth.Unreadable() }
        return jpeg
    }
}
