import SwiftUI
import SwiftData
import LoomKit

/// The first screen: tonight's story, all the others and the looms by
/// tradition, the sleep timer and the Gallery.
struct HomeView: View {
    let entries: [HomeEntry]
    let packs: [Pack]
    let previews: HomePreviews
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
    /// The tradition Home is kept to, by its pack's id; "" for all of them.
    @AppStorage("homeTradition") private var remembered = ""
    @State private var day = Tonight.day(of: .now, calendar: .current)

    var body: some View {
        GeometryReader { proxy in
            let landscape = proxy.size.width > proxy.size.height
            let (tonight, others) = HomeModel.tonight(from: entries, day: day)
            let filter = HomeModel.filter(remembered: remembered, packs: packs)
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HStack(spacing: 6) {
                            Text("Tonight's story")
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
                                HomeRow(entry: tonight, previews: previews, pictureWidth: landscape ? 100 : 140,
                                        source: HomeModel.sourceLine(packName: tonight.pack.name, source: tonight.source, packCount: packs.count),
                                        isTonight: true)
                            }
                            .buttonStyle(PressFade())
                        }
                        if let left = HomeModel.toCarryOn(from: unfinished, in: entries) {
                            Button("Carry on with \(left.entry.title)") { onCarryOn(left.entry, left.saved) }
                                .buttonStyle(PaintedButtonStyle(seed: 13))
                                .accessibilityHint("Takes up the telling where it was left")
                        }
                        if packs.count > 1, !entries.isEmpty {
                            TraditionLine(packs: packs, chosen: filter) { remembered = $0 }
                        }
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 24, alignment: .topLeading),
                                                 count: landscape ? 2 : 1),
                                  alignment: .leading, spacing: 22) {
                            ForEach(HomeModel.groups(from: others, packs: packs, filter: filter)) { group in
                                Section {
                                    ForEach(group.entries) { entry in
                                        Button {
                                            onPick(entry, landscape ? .frieze : .hanging)
                                        } label: {
                                            HomeRow(entry: entry, previews: previews, source: entry.source)
                                        }
                                        .buttonStyle(PressFade())
                                    }
                                } header: {
                                    TraditionHeading(pack: group.pack, previews: previews)
                                }
                            }
                        }
                        Text("Read by a synthetic voice. The words are the same each night; the cloth never is.")
                            .font(.fell(FellSize.caption, italic: true, relativeTo: .footnote))
                            .foregroundStyle(Theme.faint)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.bottom, 16)
                    }
                    .padding(.horizontal, 26)
                    .frame(maxWidth: Theme.pageWidth, alignment: .leading)
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)

                // Side by side, or one above the other where the letters are too
                // large for that: a word is never broken. They stay on screen, so
                // the very largest sizes stop short here, to leave the stories room.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) { footButtons }
                    VStack(spacing: 10) { footButtons }
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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

    @ViewBuilder private var footButtons: some View {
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
}

/// One line of words that keeps Home to a single tradition, or to none.
private struct TraditionLine: View {
    let packs: [Pack]
    let chosen: String
    let onChoose: (String) -> Void

    /// Each word carries half the gap on either side, so that a short one is
    /// wide enough to tap and the gaps still look the same.
    private static let halfGap: CGFloat = 12

    var body: some View {
        WordLine {
            word("All", id: "")
            ForEach(packs, id: \.id) { pack in
                word(HomeModel.filterName(pack.name), id: pack.id)
            }
        }
        // The first word stands in line with everything else on the page.
        .padding(.horizontal, -Self.halfGap)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Traditions")
    }

    private func word(_ name: String, id: String) -> some View {
        Button {
            onChoose(id)
        } label: {
            Text(name)
                .font(.fell(FellSize.control, relativeTo: .body))
                .foregroundStyle(id == chosen ? Theme.slip : Theme.faint)
                .padding(.horizontal, Self.halfGap)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressFade())
        .accessibilityAddTraits(id == chosen ? .isSelected : [])
    }
}

/// Words set one after another, going on to a new line where the first is full.
private struct WordLine: SwiftUI.Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let places = arrange(subviews, width: proposal.width ?? .infinity)
        return CGSize(width: places.map(\.maxX).max() ?? 0, height: places.map(\.maxY).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (subview, place) in zip(subviews, arrange(subviews, width: bounds.width)) {
            subview.place(at: CGPoint(x: bounds.minX + place.minX, y: bounds.minY + place.minY), proposal: ProposedViewSize(place.size))
        }
    }

    private func arrange(_ subviews: Subviews, width: CGFloat) -> [CGRect] {
        var places: [CGRect] = []
        var x: CGFloat = 0, y: CGFloat = 0, tallest: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(ProposedViewSize(width: width.isFinite ? width : nil, height: nil))
            // Half a point's grace, so that rounding never sends the last word down.
            if x > 0, x + size.width > width + 0.5 {
                x = 0
                y += tallest
                tallest = 0
            }
            places.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            x += size.width
            tallest = max(tallest, size.height)
        }
        return places
    }
}

/// A tradition's name over a strip of the border its own cloths are woven with.
private struct TraditionHeading: View {
    let pack: Pack
    let previews: HomePreviews

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(pack.name)
                .font(.fell(FellSize.mythName, italic: true, relativeTo: .title2))
                .foregroundStyle(Theme.parchment)
                .accessibilityAddTraits(.isHeader)
            WovenPicture(image: previews.strip(for: pack), aspect: HomePreviews.stripAspect)
                .frame(width: 150)
                .task { await previews.prepareStrip(for: pack) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A picture from the loom, in a space it has from the start, so that nothing moves when it comes.
private struct WovenPicture: View {
    let image: CGImage?
    let aspect: CGFloat

    var body: some View {
        Theme.kiln
            .aspectRatio(aspect, contentMode: .fit)
            .overlay(alignment: .top) {
                if let image {
                    Image(decorative: image, scale: 1)
                        .resizable()
                        .interpolation(.medium)
                        .aspectRatio(contentMode: .fit)
                        .transition(.opacity)
                }
            }
            .animation(.easeOut(duration: 0.4), value: image == nil)
            .accessibilityHidden(true)
    }
}

private struct HomeRow: View {
    let entry: HomeEntry
    let previews: HomePreviews
    var pictureWidth: CGFloat = 78
    /// Where the story comes from; nothing is shown if it is empty.
    let source: String
    /// Tonight's is shown larger than the rest.
    var isTonight = false

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Beside a picture the largest letters would have room for a few to a line.
        let placing = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
                                                   : AnyLayout(HStackLayout(alignment: .top, spacing: 18))
        placing {
            WovenPicture(image: previews.picture(for: entry), aspect: HomePreviews.aspect)
                .frame(width: pictureWidth)
                .overlay(RoughRectangle(seed: UInt64((entry.storyID ?? entry.id).count) + 5, wobble: 1.2, cornerRadius: 1).stroke(Theme.slip.opacity(0.35), lineWidth: 1))
                .task(id: entry.id) { await previews.prepare(entry) }
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.title)
                    .font(.fell(isTonight ? FellSize.tonight : FellSize.mythName, relativeTo: isTonight ? .title : .title2))
                    .foregroundStyle(Theme.slip)
                    .multilineTextAlignment(.leading)
                Text(entry.caption)
                    .font(.fell(FellSize.caption, italic: true, relativeTo: .subheadline))
                    .foregroundStyle(Theme.parchment)
                if !source.isEmpty {
                    Text(source)
                        .font(.fell(FellSize.caption - 2, relativeTo: .footnote))
                        .foregroundStyle(Theme.faint)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
