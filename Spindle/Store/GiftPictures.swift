import CoreGraphics
import Foundation
import LoomKit

/// What a given tapestry looks like before it is opened: in a message, in Files,
/// and when it is tapped there. The app and both Quick Look extensions build
/// this file; the extensions have little memory, so nothing here is large.
enum GiftPictures {
    /// The picture in a message or a file list: the cloth's first picks, as the
    /// Gallery shows it (SavedTapestry.picksInPicture), a pixel a thread.
    static let picksInThumbnail = 480
    /// The picture when it is tapped: the whole cloth, as "As a picture" draws
    /// it, but at half the size.
    static let longestInPreview = 2048

    /// Reads a file somebody was given, without moving or removing it.
    static func read(_ url: URL) throws -> GivenCloth {
        let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? .max
        guard size <= GivenCloth.largestFile else { throw GivenCloth.Unreadable() }
        return try GivenCloth(file: Data(contentsOf: url, options: .mappedIfSafe))
    }

    static func thumbnail(of given: GivenCloth) -> CGImage? {
        ClothImage.make(cloth: given.cloth, layout: given.layout, palette: given.palette, upTo: picksInThumbnail)
    }

    static func preview(of given: GivenCloth) -> CGImage? {
        ClothPicture.make(cloth: given.cloth, layout: given.layout, seed: given.seed, palette: given.palette,
                          firelight: false, longest: longestInPreview)
    }

    /// Where a picture of `size` goes, as large as it fits in `box` and centred.
    static func fit(_ size: CGSize, in box: CGSize) -> CGRect {
        guard size.width > 0, size.height > 0 else { return .zero }
        let scale = min(box.width / size.width, box.height / size.height)
        let fitted = CGSize(width: size.width * scale, height: size.height * scale)
        return CGRect(x: (box.width - fitted.width) / 2, y: (box.height - fitted.height) / 2,
                      width: fitted.width, height: fitted.height)
    }
}
