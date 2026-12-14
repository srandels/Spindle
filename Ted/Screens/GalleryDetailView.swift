import SwiftUI
import LoomKit

/// One finished cloth, full screen, to be drawn along with a finger. No
/// story is told and no music plays.
struct GalleryDetailView: View {
    let item: GalleryItem
    let onClose: () -> Void

    /// Picks back from the cloth's end. Nil until the view knows its size,
    /// when it starts at the cloth's beginning.
    @State private var lookBack: Double?

    private var firelight: Bool {
        Firelight.isDefault(hour: Calendar.current.component(.hour, from: Date()))
    }

    var body: some View {
        GeometryReader { proxy in
            let end = Double(item.cloth.endPick)
            let most = GalleryDetailView.mostLookBack(cloth: item.cloth, layout: item.layout, size: proxy.size)
            let back = min(lookBack ?? most, most)
            ZStack(alignment: .topLeading) {
                ClothView(state: ClothViewState(cloth: item.cloth, scenes: item.saved.scenes(), layout: item.layout,
                                                seed: item.saved.clothSeed, wovenPicks: end, edgePick: end, lookBack: back,
                                                showsGrowingEdge: false, firelight: firelight),
                          onDrag: { picks in lookBack = min(max(back + picks, 0), most) },
                          onTap: onClose)
                    .accessibilityElement()
                    .accessibilityLabel("\(item.saved.title), a finished tapestry")
                    .accessibilityAddTraits(.isImage)
                IconButton(icon: .close, label: "Close tapestry", firelight: firelight, action: onClose)
                    .padding(.leading, 12)
                    .padding(.top, max(proxy.safeAreaInsets.top, 12) + 4)
            }
        }
        .ignoresSafeArea()
        .background(Theme.kiln.ignoresSafeArea())
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
    }

    /// How far back shows the cloth's first pick at the view's leading edge.
    static func mostLookBack(cloth: Cloth, layout: LoomKit.Layout, size: CGSize) -> Double {
        let geometry = ClothGeometry(layout: layout, viewSize: size, edgePick: Double(cloth.endPick), lookBack: 0)
        let firstAt = geometry.position(ofPick: Double(cloth.firstPick))
        guard geometry.threadSize > 0, firstAt < 0 else { return 0 }
        return Double(-firstAt / geometry.threadSize)
    }
}
