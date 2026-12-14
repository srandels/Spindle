import Foundation
import LoomKit

/// Which story is put forward each night. It is worked out from the date
/// alone, so nothing is fetched or kept, and everyone with the same stories is
/// told the same one.
enum Tonight {
    /// A night belongs to the evening it began in: the story changes at five in
    /// the morning, not at midnight, when somebody may be half way through it.
    static let changesAtHour = 5

    /// The evening a moment belongs to, as a count of days. `calendar` says
    /// where the listener is.
    static func day(of date: Date, calendar: Calendar) -> Int {
        // Whatever calendar the phone is set to, the days are counted in one.
        var local = Calendar(identifier: .gregorian)
        local.timeZone = calendar.timeZone
        var count = Calendar(identifier: .gregorian)
        count.timeZone = TimeZone(secondsFromGMT: 0)!
        let now = local.dateComponents([.year, .month, .day, .hour], from: date)
        let midnight = count.date(from: DateComponents(year: now.year, month: now.month, day: now.day)) ?? date
        let days = Int((midnight.timeIntervalSince1970 / 86_400).rounded(.down))
        return (now.hour ?? 12) < changesAtHour ? days - 1 : days
    }

    /// Goes through all the stories in a shuffled order, then shuffles again,
    /// and never tells the same one two nights running.
    static func pick(from ids: [String], day: Int) -> String? {
        let ids = ids.sorted()
        guard !ids.isEmpty else { return nil }
        let place = ((day % ids.count) + ids.count) % ids.count
        // With one or two there is nothing to shuffle: they take turns.
        guard ids.count > 2 else { return ids[place] }
        let round = (day - place) / ids.count
        var order = shuffled(ids, round: round)
        if order.first == shuffled(ids, round: round - 1).last { order.swapAt(0, 1) }
        return order[place]
    }

    private static func shuffled(_ ids: [String], round: Int) -> [String] {
        var rng = SeededRandom(seed: hash2(round, 0x7017, seed: 0))
        var order = ids
        for i in stride(from: order.count - 1, to: 0, by: -1) { order.swapAt(i, rng.int(in: 0...i)) }
        return order
    }
}
