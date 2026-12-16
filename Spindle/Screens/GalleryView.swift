import SwiftUI
import SwiftData
import LoomKit

/// A saved tapestry with its stored picture read back.
struct GalleryItem: Identifiable {
    let saved: SavedTapestry
    let picture: CGImage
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
    let onBack: () -> Void
    let onOpen: (GalleryItem) -> Void

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavedTapestry.date, order: .reverse) private var saved: [SavedTapestry]
    @State private var removing: UUID?

    private var firelight: Bool {
        Firelight.isDefault(hour: Calendar.current.component(.hour, from: Date()))
    }

    /// Pictures already read, so that scrolling and redrawing read nothing twice.
    @State private var pictures: [UUID: CGImage] = [:]
    /// The cell whose long press has just ended: the tap that follows it is not a tap.
    @State private var pressed: UUID?

    /// Saved cloths whose picture cannot be read are left out rather than shown broken.
    private var items: [GalleryItem] {
        saved.compactMap { tapestry in
            guard let picture = pictures[tapestry.id] else { return nil }
            return GalleryItem(saved: tapestry, picture: picture)
        }
    }

    private func readPictures() {
        var all = pictures
        for tapestry in saved where all[tapestry.id] == nil {
            guard let image = ClothImage.image(fromThumbnail: tapestry.thumbnail) else { continue }
            let part = GalleryLayout.shown(width: image.width, height: image.height, isFrieze: tapestry.clothLayout == .frieze)
            all[tapestry.id] = image.cropping(to: part) ?? image
        }
        pictures = all.filter { entry in saved.contains { $0.id == entry.key } }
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
                        HStack(alignment: .top, spacing: 18) {
                            ForEach(row) { item in
                                cell(item)
                            }
                            if row.first?.layout != .frieze {
                                ForEach(0..<(columns - row.count), id: \.self) { _ in
                                    Color.clear.frame(maxWidth: .infinity).frame(height: 1)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 26)
                .padding(.bottom, 30)
                .frame(maxWidth: Theme.pageWidth, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
        }
        .background(ClayGrain().ignoresSafeArea())
        .onAppear(perform: readPictures)
        .onChange(of: saved.count) { readPictures() }
    }

    private func cell(_ item: GalleryItem) -> some View {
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
                        ThumbnailPicture(image: item.picture, firelight: firelight)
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
        modelContext.delete(item.saved)
        try? modelContext.save()
        removing = nil
    }
}
