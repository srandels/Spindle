import QuickLookThumbnailing
import UIKit

/// The picture iOS shows for a .tapestry file in Messages, Mail and Files,
/// in place of a blank page.
final class ThumbnailProvider: QLThumbnailProvider {
    override func provideThumbnail(for request: QLFileThumbnailRequest, _ handler: @escaping (QLThumbnailReply?, Error?) -> Void) {
        do {
            let given = try GiftPictures.read(request.fileURL)
            guard let image = GiftPictures.thumbnail(of: given) else { throw GivenCloth.Unreadable() }
            let place = GiftPictures.fit(CGSize(width: image.width, height: image.height), in: request.maximumSize)
            handler(QLThumbnailReply(contextSize: place.size, currentContextDrawing: {
                guard let context = UIGraphicsGetCurrentContext() else { return false }
                context.interpolationQuality = .medium
                // UIKit's context runs top to bottom; a CGImage is drawn bottom to top.
                context.translateBy(x: 0, y: place.height)
                context.scaleBy(x: 1, y: -1)
                context.draw(image, in: CGRect(origin: .zero, size: place.size))
                return true
            }), nil)
        } catch {
            handler(nil, error)
        }
    }
}
