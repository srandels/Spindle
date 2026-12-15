import SwiftUI
import LoomKit

/// One cloth from the Gallery, full screen, to be drawn along with a finger
/// while the loom's music plays quietly. An unfinished one can be taken up again.
struct GalleryDetailView: View {
    let item: GalleryItem
    /// Nil only if the app's own files cannot be read.
    let palette: Palette?
    let tuning: Tuning
    let onClose: () -> Void
    /// Takes up the story where it was left; nil when it has been told to the end.
    var onCarryOn: (() -> Void)?

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.verticalSizeClass) private var height
    @State private var music: GalleryMusic?

    /// Nil until the cloth is first moved: it starts at its beginning.
    @State private var touch: ClothTouchModel?
    @State private var driver = FrameDriver()
    @State private var scenes: [WovenScene] = []

    /// Nil until the light is changed by hand: it goes by the hour till then.
    @State private var chosenLight: Bool?

    private var firelight: Bool {
        chosenLight ?? Firelight.isDefault(hour: Calendar.current.component(.hour, from: Date()))
    }

    /// The cloth itself, unrolled only here. Nil while reading; an empty
    /// result means it could not be read.
    @State private var cloth: Cloth?
    @State private var unreadable = false

    var body: some View {
        ZStack {
            picture.ignoresSafeArea()
            // Kept clear of the edges, and on a dark ground, so that the way
            // out can be seen over any cloth.
            VStack {
                HStack {
                    IconButton(icon: .close, label: "Close tapestry", firelight: firelight, grounded: true, action: onClose)
                    Spacer()
                    if cloth != nil {
                        IconButton(icon: firelight ? .sun : .flame, label: firelight ? "By daylight" : "By firelight",
                                   firelight: firelight, grounded: true) { chosenLight = !firelight }
                    }
                }
                Spacer()
                if let onCarryOn, cloth != nil {
                    Button("Carry on the story", action: onCarryOn)
                        .buttonStyle(PaintedButtonStyle(seed: 17, firelight: firelight, grounded: true))
                        .accessibilityHint("Takes up the telling where it was left")
                        // On its side there is a bare margin to sit in, clear of the figures.
                        .frame(maxWidth: .infinity, alignment: height == .compact ? .trailing : .center)
                }
            }
            .padding(12)
        }
        .background(Theme.kiln.ignoresSafeArea())
        .onAppear {
            guard music == nil else { return }
            let made = GalleryMusic(music: MusicEngine(seed: item.saved.clothSeed, tuning: tuning))
            made.begin(title: item.saved.title)
            music = made
        }
        .onChange(of: scenePhase) { _, phase in music?.screen(visible: phase != .background) }
        .onDisappear {
            driver.stop()
            music?.end()
        }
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

    private var picture: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                Theme.kiln
                if let cloth, let palette {
                    let end = Double(cloth.endPick)
                    let most = GalleryDetailView.mostLookBack(cloth: cloth, layout: item.layout, size: proxy.size)
                    let back = min(touch?.lookBack ?? most, most)
                    ClothView(state: ClothViewState(cloth: cloth, scenes: scenes, layout: item.layout,
                                                    seed: item.saved.clothSeed, palette: palette, wovenPicks: end, edgePick: end, lookBack: back,
                                                    showsGrowingEdge: false, firelight: firelight),
                              keepsOwnTime: true,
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
                        .accessibilityLabel("\(item.saved.title), \(item.saved.isFinished ? "a finished" : "an unfinished") tapestry")
                        .accessibilityAddTraits(.isImage)
                } else if unreadable || palette == nil {
                    Text("This cloth could not be unrolled.")
                        .font(.fell(FellSize.caption, italic: true, relativeTo: .subheadline))
                        .foregroundStyle(Theme.parchment)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
    }

    /// A touch model for finished cloth: it glides, but has no edge to go home
    /// to, and neither glows nor ripples.
    private static func still(at lookBack: Double) -> ClothTouchModel {
        var model = ClothTouchModel()
        model.answers = false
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
