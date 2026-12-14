import SwiftUI

/// Spindle's pages on the web, opened in the browser: the app itself never
/// goes online. They live in a repository of their own (`docs/workflow.md`).
enum PublicPages {
    static let help = URL(string: "https://magiama9.github.io/spindle-app/support/")!
    static let privacy = URL(string: "https://magiama9.github.io/spindle-app/privacy/")!
}

/// The quiet last line of Home. Apple asks that the privacy policy can be
/// reached from inside the app.
struct PublicPageLinks: View {
    var body: some View {
        HStack(spacing: 28) {
            link("Help", to: PublicPages.help)
            link("Privacy", to: PublicPages.privacy)
        }
    }

    private func link(_ name: String, to page: URL) -> some View {
        Link(destination: page) {
            Text(name)
                .font(.fell(FellSize.caption, relativeTo: .footnote))
                .underline()
                .foregroundStyle(Theme.parchment)
                .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .accessibilityHint("Opens in your browser")
    }
}
