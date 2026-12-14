import Foundation

enum SleepSetting: Equatable, CaseIterable {
    case off, minutes15, minutes30, minutes45, minutes60, endOfStory

    var label: String {
        switch self {
        case .off: return "Off"
        case .minutes15: return "15 minutes"
        case .minutes30: return "30 minutes"
        case .minutes45: return "45 minutes"
        case .minutes60: return "60 minutes"
        case .endOfStory: return "End of story"
        }
    }

    /// How the sleep button reads.
    var buttonLabel: String {
        switch self {
        case .off: return "Sleep timer off"
        case .endOfStory: return "Sleep when the story ends"
        default: return "Sleep in \(label)"
        }
    }

    /// The setting a tap on the sleep button moves to.
    var next: SleepSetting {
        let all = SleepSetting.allCases
        return all[(all.firstIndex(of: self)! + 1) % all.count]
    }

    var seconds: TimeInterval? {
        switch self {
        case .minutes15: return 15 * 60
        case .minutes30: return 30 * 60
        case .minutes45: return 45 * 60
        case .minutes60: return 60 * 60
        case .off, .endOfStory: return nil
        }
    }
}

/// When the timer runs out, sound and screen fade over a minute rather than
/// stopping dead.
struct SleepTimer {
    static let fadeSeconds: TimeInterval = 60

    let setting: SleepSetting
    private var started: TimeInterval?
    private var storyEnd: TimeInterval?

    init(setting: SleepSetting) {
        self.setting = setting
    }

    mutating func start(now: TimeInterval) {
        started = now
    }

    mutating func storyEnded(now: TimeInterval) {
        if storyEnd == nil { storyEnd = now }
    }

    /// When the fade begins, if it ever will.
    private var fadeStart: TimeInterval? {
        switch setting {
        case .off: return nil
        case .endOfStory: return storyEnd
        default:
            guard let started, let seconds = setting.seconds else { return nil }
            return started + seconds
        }
    }

    /// 0 until the timer runs out, then rising to 1 over a minute.
    func fade(now: TimeInterval) -> Double {
        guard let fadeStart else { return 0 }
        return min(max((now - fadeStart) / SleepTimer.fadeSeconds, 0), 1)
    }

    func isExpired(now: TimeInterval) -> Bool {
        fade(now: now) >= 1
    }
}
