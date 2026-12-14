/// The feeling of a passage. It changes the borders, how busy the field is,
/// and the music.
public enum Mood: String, CaseIterable, Codable, Sendable {
    case calm, wonder, storm, dark
}

/// Something a story asks the loom to do at a particular word.
public enum Cue: Equatable, Sendable {
    /// Weave this motif. `accent` asks for the accent colour.
    case motif(String, accent: Bool)
    case mood(Mood)
    /// A change of scene.
    case section
}
