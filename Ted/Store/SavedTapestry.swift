import Foundation
import SwiftData
import LoomKit

/// A finished story's cloth, kept for the Gallery.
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
    /// A small picture of the whole cloth, so the Gallery need not unroll every cloth to list them.
    var thumbnail: Data

    init(_ finished: FinishedTapestry, date: Date) {
        id = UUID()
        storyID = finished.storyID
        title = finished.title
        self.date = date
        seed = Int64(bitPattern: finished.seed)
        styleID = finished.styleID
        layout = finished.layout.rawValue
        clothData = finished.cloth.encoded()
        scenesData = (try? JSONEncoder().encode(finished.scenes)) ?? Data()
        thumbnail = ClothImage.thumbnail(cloth: finished.cloth, layout: finished.layout) ?? Data()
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
    /// How a storyteller would say when a cloth was finished.
    static func label(for date: Date, now: Date, calendar: Calendar) -> String {
        let today = calendar.startOfDay(for: now)
        if let lastEvening = calendar.date(byAdding: .hour, value: -9, to: today),
           let morning = calendar.date(byAdding: .hour, value: 6, to: today),
           date >= lastEvening, date < morning {
            return "Last night"
        }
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
