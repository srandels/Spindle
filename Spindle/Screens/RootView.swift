import SwiftUI
import LoomKit
import Packs

/// Moves between the app's few screens the way cloth is unrolled. There is
/// no navigation bar anywhere.
struct RootView: View {
    private enum Screen {
        case home
        /// With the unfinished tapestry, if it is one to carry on with, and where closing it leads.
        case session(HomeEntry, LoomKit.Layout, SavedTapestry?, back: Way)
        case gallery
        case settings
        /// With where closing it leads.
        case detail(GalleryItem, back: Way)
        /// A cloth somebody gave, not kept yet.
        case gift(GalleryItem)

        enum Way { case home, gallery }

        var key: String {
            switch self {
            case .home: return "home"
            case .session(let entry, _, _, _): return "session-\(entry.id)"
            case .gallery: return "gallery"
            case .settings: return "settings"
            case .detail(let item, _): return "detail-\(item.id)"
            case .gift(let item): return "gift-\(item.id)"
            }
        }
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var screen = Screen.home
    @State private var entries: [HomeEntry] = []
    /// Empty only if the app's own files cannot be read.
    @State private var packs = (try? Packs.all()) ?? []
    @State private var previews = HomePreviews()
    @State private var loadFailed = false
    @State private var sleep = SleepSetting.off
    @Environment(\.modelContext) private var modelContext
    /// A cloth that came while a story was being told. Nothing interrupts a story.
    @State private var waiting: GivenCloth?
    @State private var giftUnreadable = false

    var body: some View {
        ZStack {
            ClayGrain().ignoresSafeArea()
            switch screen {
            case .home:
                HomeView(entries: entries, packs: packs, previews: previews, message: loadFailed ? HomeModel.loadFailureMessage : giftUnreadable ? "The cloth you were given could not be unrolled." : nil, sleep: $sleep,
                         onPick: { entry, layout in go(.session(entry, layout, nil, back: .home)) },
                         onCarryOn: { entry, saved in go(.session(entry, saved.clothLayout, saved, back: .home)) },
                         onLastNight: { go(.detail(GalleryItem(saved: $0), back: .home)) },
                         onGallery: { go(.gallery) },
                         onSettings: { go(.settings) })
                    .transition(.cloth(reduceMotion: reduceMotion))
            case .session(let entry, let layout, let saved, let back):
                SessionView(entry: entry, layout: layout, resuming: saved, sleep: $sleep,
                            onClose: { leaveSession(to: back == .home ? .home : .gallery) },
                            onComeBack: { leaveSession(to: .home) })
                    .id(screen.key)
                    .transition(.cloth(reduceMotion: reduceMotion))
            case .gallery:
                GalleryView(packs: packs, onBack: { go(.home) }, onOpen: { go(.detail($0, back: .gallery)) })
                    .transition(.cloth(reduceMotion: reduceMotion))
            case .settings:
                SettingsView(onBack: { go(.home) })
                    .transition(.cloth(reduceMotion: reduceMotion))
            case .detail(let item, let back):
                GalleryDetailView(item: item, palette: GalleryPalette.palette(for: item.saved, packs: packs),
                                  tuning: GalleryTuning.tuning(forStyleID: item.saved.styleID, packs: packs),
                                  onClose: { go(back == .home ? .home : .gallery) }, onCarryOn: entry(for: item).map { entry in
                    { go(.session(entry, item.layout, item.saved, back: .gallery)) }
                })
                    .id(screen.key)
                    .transition(.cloth(reduceMotion: reduceMotion))
            case .gift(let item):
                GalleryDetailView(item: item, palette: GalleryPalette.palette(for: item.saved, packs: packs),
                                  tuning: GalleryTuning.tuning(forStyleID: item.saved.styleID, packs: packs),
                                  onClose: { go(.home) }, onKeep: { keep(item) })
                    .id(screen.key)
                    .transition(.cloth(reduceMotion: reduceMotion))
            }
        }
        .onOpenURL(perform: receive)
        .task {
            guard entries.isEmpty else { return }
            let packs = packs
            let made = await Task.detached(priority: .userInitiated) { HomeModel.entries(packs: packs) }.value
            entries = made
            loadFailed = HomeModel.storiesAreMissing(from: made)
        }
    }

    /// The story to carry on with, for a tapestry that has more of it to come.
    private func entry(for item: GalleryItem) -> HomeEntry? {
        item.saved.isFinished ? nil : HomeModel.entry(forStory: item.saved.storyID, styleID: item.saved.styleID, in: entries)
    }

    private func receive(_ url: URL) {
        guard let given = try? GivenCloth.open(url) else {
            giftUnreadable = true
            if case .session = screen { return }
            return go(.home, unreadable: true)
        }
        if case .session = screen { waiting = given } else { show(given) }
    }

    /// Unrolls a cloth that came, or the one already kept if it is the same.
    private func show(_ given: GivenCloth) {
        waiting = nil
        let kept = given.alreadyKept(in: modelContext), saved = kept ?? SavedTapestry(gift: given, now: Date())
        guard ClothImage.size(ofThumbnail: saved.thumbnail) != nil else { return }
        let item = GalleryItem(saved: saved)
        go(kept == nil ? .gift(item) : .detail(item, back: .gallery))
    }

    private func keep(_ item: GalleryItem) {
        modelContext.insert(item.saved)
        try? modelContext.save()
        go(.gallery)
    }

    private func leaveSession(to next: Screen) {
        if let waiting { show(waiting) } else { go(giftUnreadable ? .home : next, unreadable: giftUnreadable) }
    }

    /// Last night's tapestry, however it was opened, need not be put forward again.
    private func look(at saved: SavedTapestry) {
        guard saved.isFinished, saved.wovenOn == nil else { return }
        let store = UserDefaults.standard
        store.set(max(store.double(forKey: HomeView.seenKey), saved.date.timeIntervalSinceReferenceDate), forKey: HomeView.seenKey)
    }

    private func go(_ next: Screen, unreadable: Bool = false) {
        giftUnreadable = unreadable
        if case .detail(let item, _) = next { look(at: item.saved) }
        withAnimation(.cloth(reduceMotion: reduceMotion)) { screen = next }
    }
}
