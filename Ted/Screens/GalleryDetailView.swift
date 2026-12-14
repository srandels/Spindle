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

    /// The cloth itself, unrolled only here. Nil while reading; an empty
    /// result means it could not be read.
    @State private var cloth: Cloth?
    @State private var unreadable = false

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                Theme.kiln
                if let cloth {
                    let end = Double(cloth.endPick)
                    let most = GalleryDetailView.mostLookBack(cloth: cloth, layout: item.layout, size: proxy.size)
                    let back = min(lookBack ?? most, most)
                    ClothView(state: ClothViewState(cloth: cloth, scenes: item.saved.scenes(), layout: item.layout,
                                                    seed: item.saved.clothSeed, wovenPicks: end, edgePick: end, lookBack: back,
                                                    showsGrowingEdge: false, firelight: firelight),
                              onDrag: { picks in lookBack = min(max(back + picks, 0), most) })
                        .accessibilityElement()
                        .accessibilityLabel("\(item.saved.title), a finished tapestry")
                        .accessibilityAddTraits(.isImage)
                } else if unreadable {
                    Text("This cloth could not be unrolled.")
                        .font(.fell(FellSize.caption, italic: true, relativeTo: .subheadline))
                        .foregroundStyle(Theme.parchment)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                IconButton(icon: .close, label: "Close tapestry", firelight: firelight, action: onClose)
                    .padding(.leading, 12)
                    .padding(.top, max(proxy.safeAreaInsets.top, 12) + 4)
            }
        }
        .ignoresSafeArea()
        .background(Theme.kiln.ignoresSafeArea())
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .task {
            if let read = try? item.saved.cloth(), read.endPick > read.firstPick {
                cloth = read
            } else {
                unreadable = true
            }
        }
    }

    /// How far back shows the cloth's first pick at the view's leading edge.
    static func mostLookBack(cloth: Cloth, layout: LoomKit.Layout, size: CGSize) -> Double {
        let geometry = ClothGeometry(layout: layout, viewSize: size, edgePick: Double(cloth.endPick), lookBack: 0)
        let firstAt = geometry.position(ofPick: Double(cloth.firstPick))
        guard geometry.threadSize > 0, firstAt < 0 else { return 0 }
        return Double(-firstAt / geometry.threadSize)
    }
}
