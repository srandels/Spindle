import SwiftUI

/// The colours of the app around the cloth. The cloth's own come from its
/// style's `Palette`.
enum Theme {
    static let clay = Color(hex: 0xC2622D)
    static let glaze = Color(hex: 0x1B1410)
    static let slip = Color(hex: 0xEAD9B5)
    static let red = Color(hex: 0x7B2A22)
    static let kiln = Color(hex: 0x120D0A)
    static let parchment = Color(hex: 0xCDB68C)

    /// Small print, and words not chosen. Every quieter text is this one shade,
    /// the faintest that small letters can be read in over Kiln.
    static let faint = Color(hex: 0x958365)

    /// Behind words and icons that lie straight on a cloth.
    static let ground = kiln.opacity(0.8)

    /// The widest a page of words and pictures grows, the same for every screen.
    static let pageWidth: CGFloat = 900

    /// Text and strokes drawn over Kiln: Slip by day, dimmer by firelight.
    static func ink(firelight: Bool) -> Color {
        firelight ? Color(hex: 0x8A7A5C) : slip
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
}
