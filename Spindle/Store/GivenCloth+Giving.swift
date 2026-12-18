import CoreTransferable
import Foundation
import SwiftData
import LoomKit

// The parts of giving a cloth that need the Gallery. The file itself is in GivenCloth.swift.

extension GivenCloth {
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

    // MARK: Keeping

    /// The same cloth in the Gallery, if it is there.
    func alreadyKept(in context: ModelContext) -> SavedTapestry? {
        let bits = Int64(bitPattern: seed), story = storyID
        let found = (try? context.fetch(FetchDescriptor<SavedTapestry>(predicate: #Predicate { $0.seed == bits && $0.storyID == story }))) ?? []
        return found.first { $0.isFinished && (try? $0.cloth()) == cloth }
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
