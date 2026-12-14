import SwiftUI
import LoomKit

/// Moves between the app's few screens the way cloth is unrolled. There is
/// no navigation bar anywhere.
struct RootView: View {
    private enum Screen {
        case home
        /// With a tapestry from the Gallery, if it is one to carry on with.
        case session(HomeEntry, LoomKit.Layout, SavedTapestry?)
        case gallery
        case detail(GalleryItem)

        var key: String {
            switch self {
            case .home: return "home"
            case .session(let entry, _, _): return "session-\(entry.id)"
            case .gallery: return "gallery"
            case .detail(let item): return "detail-\(item.id)"
            }
        }
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var screen = Screen.home
    @State private var entries: [HomeEntry] = []
    @State private var loadFailed = false
    @State private var sleep = SleepSetting.off

    var body: some View {
        ZStack {
            ClayGrain().ignoresSafeArea()
            switch screen {
            case .home:
                HomeView(entries: entries, message: loadFailed ? HomeModel.loadFailureMessage : nil, sleep: $sleep,
                         onPick: { entry, layout in go(.session(entry, layout, nil)) },
                         onGallery: { go(.gallery) })
                    .transition(.cloth(reduceMotion: reduceMotion))
            case .session(let entry, let layout, let saved):
                SessionView(entry: entry, layout: layout, resuming: saved, sleep: $sleep,
                            onClose: { go(saved == nil ? .home : .gallery) })
                    .id(screen.key)
                    .transition(.cloth(reduceMotion: reduceMotion))
            case .gallery:
                GalleryView(onBack: { go(.home) }, onOpen: { go(.detail($0)) })
                    .transition(.cloth(reduceMotion: reduceMotion))
            case .detail(let item):
                GalleryDetailView(item: item, onClose: { go(.gallery) }, onCarryOn: entry(for: item).map { entry in
                    { go(.session(entry, item.layout, item.saved)) }
                })
                    .transition(.cloth(reduceMotion: reduceMotion))
            }
        }
        .task {
            guard entries.isEmpty else { return }
            let made = await Task.detached(priority: .userInitiated) { () -> [HomeEntry] in
                guard let style = try? Style.greekBlackFigure() else { return [] }
                return (try? HomeModel.entries(style: style)) ?? []
            }.value
            entries = made
            loadFailed = made.isEmpty
        }
    }

    /// The story to carry on with, for a tapestry that has more of it to come.
    private func entry(for item: GalleryItem) -> HomeEntry? {
        item.saved.isFinished ? nil : entries.first { $0.id == item.saved.storyID }
    }

    private func go(_ next: Screen) {
        withAnimation(.cloth(reduceMotion: reduceMotion)) { screen = next }
    }
}
