/// A thread colour, as an index into a style's palette.
///
/// Raw values are stored in saved tapestries. Never renumber them.
public enum ThreadColor: UInt8, CaseIterable, Codable, Sendable {
    case clay = 0
    case glaze = 1
    case slip = 2
    case red = 3
}
