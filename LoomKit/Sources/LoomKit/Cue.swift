import Foundation

/// The feeling of a stretch of a story. It chooses the border and how busy
/// the ground is.
public enum Mood: String, CaseIterable, Codable, Sendable {
    case calm, wonder, storm, dark
}
