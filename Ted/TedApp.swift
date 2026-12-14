import SwiftUI

@main
struct TedApp: App {
    var body: some Scene {
        WindowGroup {
            Color(red: 0x12 / 255, green: 0x0D / 255, blue: 0x0A / 255)
                .ignoresSafeArea()
                .preferredColorScheme(.dark)
        }
    }
}
