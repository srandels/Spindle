import Foundation
import SwiftData
import LoomKit

/// A cloth from a story or from the endless loom, kept for the Gallery.
///
/// These are on people's devices: a new property needs a default value, so
/// that cloths kept before it existed can still be opened.
@Model
final class SavedTapestry {
    var id: UUID
    var storyID: String
    var title: String
    var date: Date
    /// The seed's bits; a seed is unsigned and the store keeps signed numbers.
    var seed: Int64
    var styleID: String
    var layout: String
    /// Large, so kept outside the store's own file.
    @Attribute(.externalStorage) var clothData: Data
    var scenesData: Data
    /// A small picture of where the cloth begins, so the Gallery need not unroll every cloth to list them.
    var thumbnail: Data
    /// How many picks were woven when the picture was made; 0 for cloths kept before this was noted.
    var thumbnailPicks: Int = 0
    /// False while there is more of the story to tell.
    var isFinished: Bool = true
    /// Seconds into the telling, to take an unfinished one up from.
    var position: Double = 0
    /// The day it was woven, if somebody gave it: `date` is then the day it came.
    var wovenOn: Date?
    /// A gift's own colours, for when its tradition is not in this app.
    var ownPalette: Data?

    init(_ finished: WovenTapestry, palette: Palette, date: Date) {
        id = finished.id
        storyID = finished.storyID
        title = finished.title
        self.date = date
        seed = Int64(bitPattern: finished.seed)
        styleID = finished.styleID
        layout = finished.layout.rawValue
        clothData = finished.cloth.encoded()
        scenesData = (try? JSONEncoder().encode(finished.scenes)) ?? Data()
        thumbnail = ClothImage.thumbnail(cloth: finished.cloth, layout: finished.layout, palette: palette, picks: SavedTapestry.picksInPicture) ?? Data()
        thumbnailPicks = finished.cloth.endPick
        isFinished = finished.isFinished
        position = finished.position
    }

    /// A cloth somebody gave.
    convenience init(gift: GivenCloth, now: Date) {
        self.init(WovenTapestry(storyID: gift.storyID, title: gift.title, seed: gift.seed, styleID: gift.styleID, layout: gift.layout,
                                cloth: gift.cloth, scenes: []), palette: gift.palette, date: now)
        var noon = gift.woven
        noon.hour = 12
        wovenOn = Calendar(identifier: .gregorian).date(from: noon)
        ownPalette = try? JSONEncoder().encode([gift.palette.day, gift.palette.firelight])
    }

    /// The colours it came with. Nil for a cloth woven here.
    var broughtPalette: Palette? {
        guard let ownPalette, let colours = try? JSONDecoder().decode([[UInt32]].self, from: ownPalette), colours.count == 2 else { return nil }
        return try? Palette(day: colours[0], firelight: colours[1])
    }

    /// More picks than a Gallery cell shows: the picture holds no more than this,
    /// and past it need not be made again.
    static let picksInPicture = 480

    /// Keeps a tapestry, or brings the one already kept up to date.
    static func keep(_ woven: WovenTapestry, palette: Palette, in context: ModelContext, now: Date) {
        let id = woven.id
        let found = try? context.fetch(FetchDescriptor<SavedTapestry>(predicate: #Predicate { $0.id == id })).first
        if let found {
            found.update(woven, palette: palette, now: now)
        } else {
            context.insert(SavedTapestry(woven, palette: palette, date: now))
        }
        try? context.save()
    }

    private func update(_ woven: WovenTapestry, palette: Palette, now: Date) {
        // A cloth is dated by its story; what is woven afterwards does not change that.
        if !isFinished { date = now }
        if layout != woven.layout.rawValue || thumbnailPicks < SavedTapestry.picksInPicture {
            thumbnail = ClothImage.thumbnail(cloth: woven.cloth, layout: woven.layout, palette: palette, picks: SavedTapestry.picksInPicture) ?? thumbnail
            thumbnailPicks = woven.cloth.endPick
        }
        layout = woven.layout.rawValue
        clothData = woven.cloth.encoded()
        scenesData = (try? JSONEncoder().encode(woven.scenes)) ?? scenesData
        isFinished = woven.isFinished
        position = woven.position
    }

    /// The tapestry as it was kept, to weave on from. Nil if the cloth cannot be read.
    func woven() -> WovenTapestry? {
        guard let cloth = try? cloth() else { return nil }
        return WovenTapestry(storyID: storyID, title: title, seed: clothSeed, styleID: styleID, layout: clothLayout,
                             cloth: cloth, scenes: scenes(), isFinished: isFinished, position: position, id: id)
    }

    func cloth() throws -> Cloth {
        try Cloth(decoding: clothData)
    }

    func scenes() -> [WovenScene] {
        (try? JSONDecoder().decode([WovenScene].self, from: scenesData)) ?? []
    }

    var clothLayout: Layout {
        Layout(rawValue: layout) ?? .hanging
    }

    var clothSeed: UInt64 {
        UInt64(bitPattern: seed)
    }
}

enum GalleryDate {
    /// Between yesterday afternoon and this morning, once it is morning.
    static func isLastNight(_ date: Date, now: Date, calendar: Calendar) -> Bool {
        let today = calendar.startOfDay(for: now)
        guard let lastEvening = calendar.date(byAdding: .hour, value: -9, to: today),
              let morning = calendar.date(byAdding: .hour, value: 6, to: today) else { return false }
        return now >= morning && date >= lastEvening && date < morning
    }

    /// How a storyteller would say when a cloth was finished.
    static func label(for date: Date, now: Date, calendar: Calendar) -> String {
        let today = calendar.startOfDay(for: now)
        let hour = calendar.component(.hour, from: now)
        if hour < 6 || hour >= 18, date <= now,
           let evening = calendar.date(byAdding: .hour, value: hour < 6 ? -6 : 18, to: today), date >= evening {
            return "Tonight"
        }
        if isLastNight(date, now: now, calendar: calendar) { return "Last night" }
        if calendar.isDate(date, inSameDayAs: now) { return "Today" }
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = calendar.locale ?? Locale(identifier: "en_GB")
        if let sixDaysAgo = calendar.date(byAdding: .day, value: -6, to: today), date >= sixDaysAgo, date < now {
            formatter.dateFormat = "EEEE"
        } else {
            formatter.dateFormat = "d MMMM"
        }
        return formatter.string(from: date)
    }
}

enum GalleryCaption {
    static func text(for saved: SavedTapestry, now: Date, calendar: Calendar) -> String {
        if let woven = saved.wovenOn {
            let formatter = DateFormatter()
            formatter.calendar = calendar
            formatter.timeZone = calendar.timeZone
            formatter.locale = Locale(identifier: "en_GB")
            formatter.dateFormat = calendar.isDate(woven, equalTo: now, toGranularity: .year) ? "d MMMM" : "d MMMM yyyy"
            return "A gift, woven \(formatter.string(from: woven))"
        }
        let day = GalleryDate.label(for: saved.date, now: now, calendar: calendar)
        return saved.isFinished ? day : "\(day), unfinished"
    }
}
