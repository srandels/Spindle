import SwiftUI
import SwiftData
import LoomKit

/// The first screen: tonight's myth, all the others, the loom, the sleep timer
/// and the Gallery.
struct HomeView: View {
    let entries: [HomeEntry]
    /// Said in place of the stories when they could not be loaded.
    var message: String?
    @Binding var sleep: SleepSetting
    let onPick: (HomeEntry, LoomKit.Layout) -> Void
    /// Takes up an unfinished story where it was left.
    let onCarryOn: (HomeEntry, SavedTapestry) -> Void
    let onGallery: () -> Void
    let onSettings: () -> Void

    @Environment(\.scenePhase) private var scenePhase
    @Query(filter: #Predicate<SavedTapestry> { !$0.isFinished }, sort: \SavedTapestry.date, order: .reverse) private var unfinished: [SavedTapestry]
    @State private var day = Tonight.day(of: .now, calendar: .current)

    var body: some View {
        GeometryReader { proxy in
            let landscape = proxy.size.width > proxy.size.height
            let (tonight, others) = HomeModel.tonight(from: entries, day: day)
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HStack(spacing: 6) {
                            Text("Tonight's myth")
                                .font(.fell(FellSize.screenTitle, relativeTo: .largeTitle))
                                .foregroundStyle(Theme.slip)
                                .accessibilityAddTraits(.isHeader)
                            Spacer(minLength: 0)
                            IconButton(icon: .settings, label: "Settings", size: 24, action: onSettings)
                                .padding(.trailing, -16)
                        }
                        .padding(.top, 16)
                        .padding(.bottom, -12)
                        if let message {
                            Text(message)
                                .font(.fell(FellSize.control, italic: true, relativeTo: .body))
                                .foregroundStyle(Theme.parchment)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if let tonight {
                            Button {
                                onPick(tonight, landscape ? .frieze : .hanging)
                            } label: {
                                HomeRow(entry: tonight, pictureWidth: landscape ? 100 : 140, isTonight: true)
                            }
                            .buttonStyle(RowPress())
                        }
                        if let left = HomeModel.toCarryOn(from: unfinished, in: entries) {
                            Button("Carry on with \(left.entry.title)") { onCarryOn(left.entry, left.saved) }
                                .buttonStyle(PaintedButtonStyle(seed: 13))
                                .accessibilityHint("Takes up the telling where it was left")
                        }
                        if tonight != nil {
                            Text("Or another")
                                .font(.fell(FellSize.mythName, italic: true, relativeTo: .title2))
                                .foregroundStyle(Theme.parchment)
                                .accessibilityAddTraits(.isHeader)
                                .padding(.top, 10)
                        }
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 24, alignment: .topLeading),
                                                 count: landscape ? 2 : 1),
                                  alignment: .leading, spacing: 22) {
                            ForEach(others) { entry in
                                Button {
                                    onPick(entry, landscape ? .frieze : .hanging)
                                } label: {
                                    HomeRow(entry: entry)
                                }
                                .buttonStyle(RowPress())
                            }
                        }
                        Text("Read by a synthetic voice. The words are the same each night; the cloth never is.")
                            .font(.fell(FellSize.caption, italic: true, relativeTo: .footnote))
                            .foregroundStyle(Theme.parchment.opacity(0.75))
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.bottom, 16)
                    }
                    .padding(.horizontal, 26)
                    .frame(maxWidth: 900, alignment: .leading)
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)

                HStack(spacing: 16) {
                    Button {
                        sleep = sleep.next
                    } label: {
                        HStack(spacing: 10) {
                            LoomIcon.moon.view(size: 20)
                            Text(sleep.buttonLabel)
                        }
                    }
                    .buttonStyle(PaintedButtonStyle(seed: 21))
                    .accessibilityHint("Changes when the story and music fade out")

                    Button("Gallery", action: onGallery)
                        .buttonStyle(PaintedButtonStyle(seed: 34))
                }
                .padding(.horizontal, 26)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity)
            }
        }
        .background(ClayGrain().ignoresSafeArea())
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { day = Tonight.day(of: .now, calendar: .current) }
        }
    }
}

private struct HomeRow: View {
    let entry: HomeEntry
    var pictureWidth: CGFloat = 78
    /// Tonight's is shown larger than the rest.
    var isTonight = false

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            ClothPicture(cloth: entry.preview.cloth, layout: entry.preview.layout, palette: entry.preview.palette)
                .frame(width: pictureWidth)
                .overlay(RoughRectangle(seed: UInt64((entry.storyID ?? entry.id).count) + 5, wobble: 1.2, cornerRadius: 1).stroke(Theme.slip.opacity(0.35), lineWidth: 1))
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.title)
                    .font(.fell(isTonight ? FellSize.tonight : FellSize.mythName, relativeTo: isTonight ? .title : .title2))
                    .foregroundStyle(Theme.slip)
                    .multilineTextAlignment(.leading)
                Text(entry.caption)
                    .font(.fell(FellSize.caption, italic: true, relativeTo: .subheadline))
                    .foregroundStyle(Theme.parchment)
                if !entry.source.isEmpty {
                    Text(entry.source)
                        .font(.fell(FellSize.caption - 2, relativeTo: .footnote))
                        .foregroundStyle(Theme.parchment.opacity(0.6))
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(.top, 4)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

private struct RowPress: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.6 : 1)
    }
}
