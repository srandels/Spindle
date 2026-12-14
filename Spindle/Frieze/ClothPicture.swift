import SwiftUI
import LoomKit

/// A still picture of a whole cloth, scaled to whatever space it is given.
struct ClothPicture: View {
    let cloth: Cloth
    let layout: LoomKit.Layout
    let palette: Palette
    var firelight = false

    @State private var image: CGImage?

    /// Width over height of the whole cloth.
    var aspect: CGFloat {
        let picks = CGFloat(max(cloth.endPick - cloth.firstPick, 1))
        let across = CGFloat(layout.across)
        return layout == .hanging ? across / picks : picks / across
    }

    var body: some View {
        ZStack {
            Theme.kiln
            if let image {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .interpolation(.medium)
            }
        }
        .aspectRatio(aspect, contentMode: .fit)
        .task(id: firelight) {
            image = ClothImage.make(cloth: cloth, layout: layout, palette: palette, firelight: firelight)
        }
        .accessibilityHidden(true)
    }
}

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
