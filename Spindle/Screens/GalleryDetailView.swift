import SwiftUI
import LoomKit

/// One finished cloth, full screen, to be drawn along with a finger. No
/// story is told and no music plays.
struct GalleryDetailView: View {
    let item: GalleryItem
    let onClose: () -> Void

    /// Nil until the cloth is first moved: it starts at its beginning.
    @State private var touch: ClothTouchModel?
    @State private var driver = FrameDriver()
    @State private var scenes: [WovenScene] = []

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
                    let back = min(touch?.lookBack ?? most, most)
                    ClothView(state: ClothViewState(cloth: cloth, scenes: scenes, layout: item.layout,
                                                    seed: item.saved.clothSeed, wovenPicks: end, edgePick: end, lookBack: back,
                                                    showsGrowingEdge: false, firelight: firelight),
                              onTouches: { points, geometry in
                                  var now = touch ?? GalleryDetailView.still(at: most)
                                  _ = now.touchesChanged(points, geometry: geometry, scenes: [])
                                  touch = now
                              },
                              onDrag: { touch?.dragged(byPicks: $0, maxLookBack: most) },
                              onRelease: { velocity in
                                  touch?.released(velocity: velocity)
                                  if velocity != 0 { glide() }
                              })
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
        .onDisappear { driver.stop() }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .task {
            if let read = try? item.saved.cloth(), read.endPick > read.firstPick {
                scenes = item.saved.scenes()
                cloth = read
            } else {
                unreadable = true
            }
        }
    }

    /// A touch model for finished cloth: it glides, but has no edge to go home
    /// to, and neither glows nor ripples.
    private static func still(at lookBack: Double) -> ClothTouchModel {
        var model = ClothTouchModel()
        model.firelight = true
        model.returnsHome = false
        model.lookBack = lookBack
        return model
    }

    /// Runs the screen's clock only for as long as the cloth is gliding.
    private func glide() {
        var last: TimeInterval?
        driver.quick = true
        driver.start { [driver] now in
            let before = touch?.lookBack
            touch?.step(dt: min(now - (last ?? now - 1.0 / 120), 0.1))
            last = now
            if touch?.lookBack == before { driver.stop() }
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
