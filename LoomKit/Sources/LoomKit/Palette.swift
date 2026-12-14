import Foundation

public enum PaletteError: Error, Equatable {
    /// A palette has one colour for each thread slot, by day and by firelight.
    case wrongCount
}

/// The colours a style's cloth is seen in, by day and by firelight.
public struct Palette: Equatable, Sendable {
    /// 0xRRGGBB for each thread slot, indexed by `ThreadColor.rawValue`.
    public let day: [UInt32]
    public let firelight: [UInt32]

    public init(day: [UInt32], firelight: [UInt32]) throws {
        let slots = ThreadColor.allCases.count
        guard day.count == slots, firelight.count == slots else { throw PaletteError.wrongCount }
        self.day = day
        self.firelight = firelight
    }

    public func hex(_ thread: ThreadColor, firelight: Bool = false) -> UInt32 {
        (firelight ? self.firelight : day)[Int(thread.rawValue)]
    }

    /// WCAG contrast ratio between two thread slots in one mode: 1 for the
    /// same colour, 21 for black on white.
    public func contrast(_ a: ThreadColor, _ b: ThreadColor, firelight: Bool) -> Double {
        let la = Palette.luminance(hex(a, firelight: firelight)), lb = Palette.luminance(hex(b, firelight: firelight))
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }

    /// WCAG relative luminance of an sRGB colour.
    private static func luminance(_ hex: UInt32) -> Double {
        func linear(_ shift: UInt32) -> Double {
            let c = Double((hex >> shift) & 0xFF) / 255
            return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(16) + 0.7152 * linear(8) + 0.0722 * linear(0)
    }
}
