import SwiftUI
import LoomKit

/// Moves between the app's few screens the way cloth is unrolled. There is
/// no navigation bar anywhere.
struct RootView: View {
    private enum Screen {
        case home
        case session(HomeEntry, LoomKit.Layout)
        case gallery
        case detail(GalleryItem)

        var key: String {
            switch self {
            case .home: return "home"
            case .session(let entry, _): return "session-\(entry.id)"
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
                         onPick: { entry, layout in go(.session(entry, layout)) },
                         onGallery: { go(.gallery) })
                    .transition(.cloth(reduceMotion: reduceMotion))
            case .session(let entry, let layout):
                SessionView(entry: entry, layout: layout, sleep: $sleep, onClose: { go(.home) })
                    .id(screen.key)
                    .transition(.cloth(reduceMotion: reduceMotion))
            case .gallery:
                GalleryView(onBack: { go(.home) }, onOpen: { go(.detail($0)) })
                    .transition(.cloth(reduceMotion: reduceMotion))
            case .detail(let item):
                GalleryDetailView(item: item, onClose: { go(.gallery) })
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

    private func go(_ next: Screen) {
        withAnimation(.cloth(reduceMotion: reduceMotion)) { screen = next }
    }
}
