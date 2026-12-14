import SwiftUI
import SwiftData

@main
struct TedApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
                .statusBarHidden()
                .persistentSystemOverlays(.hidden)
        }
        .modelContainer(for: SavedTapestry.self)
    }
}
