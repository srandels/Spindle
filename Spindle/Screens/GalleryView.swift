import SwiftUI
import SwiftData
import LoomKit

struct GalleryItem: Identifiable {
    let saved: SavedTapestry
    /// The flat picture kept with it, unpacked each time it is asked for.
    var picture: CGImage? { ClothImage.image(fromThumbnail: saved.thumbnail) }
    var id: UUID { saved.id }
    var layout: LoomKit.Layout { saved.clothLayout }
}

enum GalleryLayout {
    /// Width over height of a hanging's cell, and of a frieze's.
    static let hangingAspect: CGFloat = 5.0 / 8.0
    static let friezeAspect: CGFloat = 5.0 / 2.0

    /// The part of a saved picture a cell shows, in the picture's pixels. A
    /// whole story is far longer than it is wide and would be a sliver, so the
    /// cell shows where the cloth begins, at full width; the whole is a tap away.
    static func shown(width: Int, height: Int, isFrieze: Bool) -> CGRect {
        if isFrieze {
            let most = Int((CGFloat(height) * friezeAspect).rounded(.down))
            return CGRect(x: 0, y: 0, width: min(width, max(most, 1)), height: height)
        }
        let most = Int((CGFloat(width) / hangingAspect).rounded(.down))
        return CGRect(x: 0, y: 0, width: width, height: min(height, max(most, 1)))
    }

    /// Space at either side of the page, and between two cells.
    static let margin: CGFloat = 26
    static let gap: CGFloat = 18

    static func cellWidth(page: CGFloat, columns: Int, isFrieze: Bool) -> CGFloat {
        let inside = max(min(page, Theme.pageWidth) - 2 * margin, 1), columns = isFrieze ? 1 : max(columns, 1)
        return max((inside - gap * CGFloat(columns - 1)) / CGFloat(columns), 1)
    }

    /// Hanging cloths sit side by side; a frieze takes a row to itself.
    /// Order is kept, newest first.
    static func rows<Item>(_ items: [Item], columns: Int, isFrieze: (Item) -> Bool) -> [[Item]] {
        var rows: [[Item]] = []
        var row: [Item] = []
        for item in items {
            if isFrieze(item) {
                if !row.isEmpty { rows.append(row); row = [] }
                rows.append([item])
            } else {
                row.append(item)
                if row.count == max(columns, 1) { rows.append(row); row = [] }
            }
        }
        if !row.isEmpty { rows.append(row) }
        return rows
    }
}

enum GalleryPalette {
    /// A gift whose tradition is not in this app keeps the colours it came in.
    static func palette(for saved: SavedTapestry, packs: [Pack]) -> Palette? {
        if let brought = saved.broughtPalette, !packs.contains(where: { $0.style.id == saved.styleID }) { return brought }
        return palette(forStyleID: saved.styleID, packs: packs)
    }

    /// The colours a kept cloth was woven in. If its tradition is no longer in
    /// the app, the first one's: a cloth always opens. Nil only with no packs at all.
    static func palette(forStyleID id: String, packs: [Pack]) -> Palette? {
        (packs.first { $0.style.id == id } ?? packs.first)?.style.palette
    }
}

enum GalleryTuning {
    /// The music of the tradition a kept cloth was woven in, or the first one's if it has left the app.
    static func tuning(forStyleID id: String, packs: [Pack]) -> Tuning {
        (packs.first { $0.style.id == id } ?? packs.first)?.tuning ?? .dorian
    }
}

/// Every cloth kept from the loom, finished or not.
struct GalleryView: View {
    let packs: [Pack]
    let onBack: () -> Void
    let onOpen: (GalleryItem) -> Void

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavedTapestry.date, order: .reverse) private var saved: [SavedTapestry]
    @State private var removing: UUID?

    private var firelight: Bool {
        Firelight.isDefault(hour: Calendar.current.component(.hour, from: Date()))
    }

    /// How big each stored picture is, for those that can be read. The
    /// pictures themselves are read cell by cell, as they are seen.
    @State private var sizes: [UUID: CGSize] = [:]
    /// The cell whose long press has just ended: the tap that follows it is not a tap.
    @State private var pressed: UUID?

    /// Saved cloths whose picture cannot be read are left out rather than shown broken.
    private var items: [GalleryItem] {
        saved.filter { sizes[$0.id] != nil }.map { GalleryItem(saved: $0) }
    }

    private func measure() {
        var all = sizes
        for tapestry in saved where all[tapestry.id] == nil { all[tapestry.id] = ClothImage.size(ofThumbnail: tapestry.thumbnail) }
        sizes = all.filter { entry in saved.contains { $0.id == entry.key } }
    }

    var body: some View {
        GeometryReader { proxy in
            let columns = proxy.size.width > proxy.size.height ? 4 : 2
            let shown = self.items
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 6) {
                        IconButton(icon: .back, label: "Back to the stories", action: onBack)
                        Text("Gallery")
                            .font(.fell(FellSize.screenTitle, relativeTo: .largeTitle))
                            .foregroundStyle(Theme.slip)
                            .accessibilityAddTraits(.isHeader)
                    }
                    .padding(.top, 14)
                    .padding(.leading, -14)

                    Text(shown.isEmpty ? "Nothing woven yet. What the loom weaves for you is kept here."
                                       : "Every tapestry from the loom. No two are woven the same, and an unfinished one can be taken up again.")
                        .font(.fell(FellSize.caption, italic: true, relativeTo: .subheadline))
                        .foregroundStyle(Theme.parchment)
                        .fixedSize(horizontal: false, vertical: true)

                    let rows = GalleryLayout.rows(shown, columns: columns) { $0.layout == .frieze }
                    ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                        HStack(alignment: .top, spacing: GalleryLayout.gap) {
                            ForEach(row) { item in
                                cell(item, width: GalleryLayout.cellWidth(page: proxy.size.width, columns: columns, isFrieze: item.layout == .frieze))
                            }
                            if row.first?.layout != .frieze {
                                ForEach(0..<(columns - row.count), id: \.self) { _ in
                                    Color.clear.frame(maxWidth: .infinity).frame(height: 1)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, GalleryLayout.margin)
                .padding(.bottom, 30)
                .frame(maxWidth: Theme.pageWidth, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
        }
        .background(ClayGrain().ignoresSafeArea())
        .onAppear(perform: measure)
        .onChange(of: saved.count) { measure() }
    }

    private func cell(_ item: GalleryItem, width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                if pressed == item.id {
                    pressed = nil
                } else if removing != nil {
                    removing = nil
                } else {
                    onOpen(item)
                }
            } label: {
                // A cell five wide to eight tall for a hanging, five to two for a frieze,
                // filled across by the beginning of the cloth.
                Color.clear
                    .aspectRatio(item.layout == .hanging ? GalleryLayout.hangingAspect : GalleryLayout.friezeAspect, contentMode: .fit)
                    .overlay(alignment: .topLeading) {
                        GalleryCellPicture(saved: item.saved, size: sizes[item.id] ?? .zero, width: width,
                                           palette: GalleryPalette.palette(for: item.saved, packs: packs), firelight: firelight)
                    }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressFade())
            .accessibilityLabel("\(item.saved.title), \(caption(item))")
            .accessibilityHint("Opens the tapestry")
            .accessibilityAction(named: "Remove") { remove(item) }
            .simultaneousGesture(LongPressGesture(minimumDuration: 0.6).onEnded { _ in
                removing = item.id
                pressed = item.id
            })

            Text(item.saved.title)
                .font(.fell(FellSize.control, relativeTo: .headline))
                .foregroundStyle(Theme.slip)
                .accessibilityHidden(true)

            if removing == item.id {
                Button("Remove") { remove(item) }
                    .buttonStyle(PaintedButtonStyle(seed: 55))
            } else {
                Text(caption(item))
                    .font(.fell(FellSize.caption, italic: true, relativeTo: .subheadline))
                    .foregroundStyle(Theme.parchment)
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func caption(_ item: GalleryItem) -> String {
        GalleryCaption.text(for: item.saved, now: Date(), calendar: .current)
    }

    private func remove(_ item: GalleryItem) {
        let id = item.id
        Task { await GalleryPictures.shared.forget(id) }
        modelContext.delete(item.saved)
        try? modelContext.save()
        removing = nil
    }
}

/// One cell's picture: the flat one kept with the cloth, and over it raised
/// thread as soon as there is some. Holds both only while the cell is seen.
private struct GalleryCellPicture: View {
    let saved: SavedTapestry
    /// The flat picture's, in pixels, which are threads.
    let size: CGSize
    let width: CGFloat
    let palette: Palette?
    let firelight: Bool

    @Environment(\.displayScale) private var displayScale
    @Environment(\.modelContext) private var modelContext
    @State private var flat: CGImage?
    @State private var relief: CGImage?

    private var shown: CGRect {
        GalleryLayout.shown(width: Int(size.width), height: Int(size.height), isFrieze: saved.clothLayout == .frieze)
    }

    private var key: GalleryPictures.Key {
        let hanging = saved.clothLayout == .hanging
        return .init(id: saved.id, layout: saved.clothLayout, picks: Int(hanging ? shown.height : shown.width),
                     pixelWidth: Int((width * displayScale).rounded()))
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if let flat { ThumbnailPicture(image: flat, firelight: firelight) }
            if let relief { ThumbnailPicture(image: relief, firelight: firelight).transition(.opacity) }
        }
        .onAppear {
            guard flat == nil else { return }
            flat = ClothImage.image(fromThumbnail: saved.thumbnail).flatMap { $0.cropping(to: shown) ?? $0 }
        }
        .onDisappear {
            flat = nil
            relief = nil
        }
        .task(id: key) {
            guard let palette else { return }
            let id = saved.id, container = modelContext.container
            // Read away from the main thread, and only if the picture has to be made.
            let picture = await GalleryPictures.shared.picture(for: key, seed: saved.clothSeed, palette: palette) {
                let found = try ModelContext(container).fetch(FetchDescriptor<SavedTapestry>(predicate: #Predicate { $0.id == id })).first
                guard let found else { throw CocoaError(.fileNoSuchFile) }
                return try found.cloth()
            }
            guard let picture, !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.2)) { relief = picture }
        }
    }
}
