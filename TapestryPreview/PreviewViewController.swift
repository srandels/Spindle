import QuickLook
import UIKit

/// What opens when somebody taps a .tapestry file in Messages, Mail or Files:
/// the whole cloth, its name, and how to keep it. Spindle itself unrolls it
/// with its music; a preview cannot open the app, so it says how.
final class PreviewViewController: UIViewController, QLPreviewingController {
    private let picture = UIImageView()
    private let name = UILabel()
    private let how = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Kiln, Slip and the small print's faint, as in the app (Spindle/Theme/Theme.swift).
        func hex(_ rgb: UInt32) -> UIColor {
            UIColor(red: CGFloat(rgb >> 16 & 0xFF) / 255, green: CGFloat(rgb >> 8 & 0xFF) / 255, blue: CGFloat(rgb & 0xFF) / 255, alpha: 1)
        }
        view.backgroundColor = hex(0x120D0A)
        picture.contentMode = .scaleAspectFit
        picture.accessibilityIgnoresInvertColors = true
        name.font = UIFontMetrics(forTextStyle: .title2).scaledFont(for: UIFont(name: "IMFellDWPica-Regular", size: 26) ?? .preferredFont(forTextStyle: .title2))
        how.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: UIFont(name: "IMFellDWPica-Italic", size: 18) ?? .preferredFont(forTextStyle: .body))
        name.textColor = hex(0xEAD9B5)
        how.textColor = hex(0x958365)
        for label in [name, how] {
            label.textAlignment = .center
            label.numberOfLines = 0
            label.adjustsFontForContentSizeCategory = true
        }
        how.text = "To keep it and hear its music, share it to Spindle."
        let column = UIStackView(arrangedSubviews: [picture, name, how])
        column.axis = .vertical
        column.spacing = 12
        column.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(column)
        let edge = view.layoutMarginsGuide
        NSLayoutConstraint.activate([
            column.leadingAnchor.constraint(equalTo: edge.leadingAnchor),
            column.trailingAnchor.constraint(equalTo: edge.trailingAnchor),
            column.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            column.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
        ])
        picture.setContentHuggingPriority(.defaultLow, for: .vertical)
        picture.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
    }

    func preparePreviewOfFile(at url: URL) async throws {
        let made = try await Task.detached(priority: .userInitiated) { () throws -> (String, CGImage) in
            let given = try GiftPictures.read(url)
            guard let image = GiftPictures.preview(of: given) else { throw GivenCloth.Unreadable() }
            return (given.title, image)
        }.value
        picture.image = UIImage(cgImage: made.1)
        picture.accessibilityLabel = made.0.isEmpty ? "A tapestry" : "A tapestry: \(made.0)"
        picture.isAccessibilityElement = true
        name.text = made.0
    }
}
