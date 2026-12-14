import SwiftUI
import LoomKit

/// A still picture of a whole cloth, scaled to whatever space it is given.
struct ClothPicture: View {
    let cloth: Cloth
    let layout: LoomKit.Layout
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
            image = ClothImage.make(cloth: cloth, layout: layout, firelight: firelight)
        }
        .accessibilityHidden(true)
    }
}
