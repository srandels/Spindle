import SwiftUI

@main
struct TedApp: App {
    var body: some Scene {
        WindowGroup {
            ClayGrain()
                .preferredColorScheme(.dark)
                .statusBarHidden()
                .persistentSystemOverlays(.hidden)
        }
    }
}
