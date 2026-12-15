import SwiftUI

/// A saved cloth's stored picture. By firelight it is shown dimmed.
struct ThumbnailPicture: View {
    let image: CGImage
    var firelight = false

    var body: some View {
        Image(decorative: image, scale: 1)
            .resizable()
            .interpolation(.medium)
            .aspectRatio(CGFloat(image.width) / CGFloat(max(image.height, 1)), contentMode: .fit)
            .overlay(Theme.kiln.opacity(firelight ? 0.5 : 0))
            .accessibilityHidden(true)
    }
}
