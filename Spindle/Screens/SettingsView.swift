import SwiftUI

/// Spindle's pages on the web, opened in the browser: the app itself never
/// goes online. They live in a repository of their own (`docs/workflow.md`).
enum PublicPages {
    static let help = URL(string: "https://magiama9.github.io/spindle-app/support/")!
    static let privacy = URL(string: "https://magiama9.github.io/spindle-app/privacy/")!
}

enum AppVersion {
    /// The version and build, to quote when asking for help.
    static func label(from info: [String: Any]?) -> String? {
        guard let version = info?["CFBundleShortVersionString"] as? String else { return nil }
        guard let build = info?["CFBundleVersion"] as? String else { return "Version \(version)" }
        return "Version \(version), build \(build)"
    }
}

/// A short list of rows. Apple asks that the privacy policy can be reached
/// from inside the app, and this is where.
struct SettingsView: View {
    let onBack: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    IconButton(icon: .back, label: "Back to myths", action: onBack)
                    Text("Settings")
                        .font(.fell(FellSize.screenTitle, relativeTo: .largeTitle))
                        .foregroundStyle(Theme.slip)
                        .accessibilityAddTraits(.isHeader)
                }
                .padding(.top, 14)
                .padding(.leading, -14)
                .padding(.bottom, 6)

                Link(destination: PublicPages.help) {
                    SettingsRow(title: "Help", caption: "Common questions, and how to get in touch")
                }
                .accessibilityHint("Opens in your browser")
                Link(destination: PublicPages.privacy) {
                    SettingsRow(title: "Privacy", caption: "Spindle collects nothing about you")
                }
                .accessibilityHint("Opens in your browser")

                if let version = AppVersion.label(from: Bundle.main.infoDictionary) {
                    Text(version)
                        .font(.fell(FellSize.caption, italic: true, relativeTo: .footnote))
                        .foregroundStyle(Theme.parchment.opacity(0.75))
                        .padding(.top, 18)
                }
            }
            .padding(.horizontal, 26)
            .padding(.bottom, 30)
            .frame(maxWidth: 900, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .background(ClayGrain().ignoresSafeArea())
    }
}

/// One line of Settings: what it is, and a few words about it.
private struct SettingsRow: View {
    let title: String
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.fell(FellSize.mythName, relativeTo: .title2))
                .foregroundStyle(Theme.slip)
            Text(caption)
                .font(.fell(FellSize.caption, italic: true, relativeTo: .subheadline))
                .foregroundStyle(Theme.parchment)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
