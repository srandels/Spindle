import SwiftUI
import LoomKit

/// The palette. By day the cloth is black-figure: glaze figures on clay. By
/// firelight it is red-figure: the ground goes dark and the figures glow.
enum Theme {
    static let clay = Color(hex: 0xC2622D)
    static let glaze = Color(hex: 0x1B1410)
    static let slip = Color(hex: 0xEAD9B5)
    static let red = Color(hex: 0x7B2A22)
    static let kiln = Color(hex: 0x120D0A)
    static let parchment = Color(hex: 0xCDB68C)

    static func hex(_ thread: ThreadColor, firelight: Bool = false) -> UInt32 {
        if firelight {
            switch thread {
            case .clay: return 0x140E0B
            case .glaze: return 0x8A4520
            case .slip: return 0x6E5F45
            case .red: return 0x5A2018
            }
        }
        switch thread {
        case .clay: return 0xC2622D
        case .glaze: return 0x1B1410
        case .slip: return 0xEAD9B5
        case .red: return 0x7B2A22
        }
    }

    static func color(_ thread: ThreadColor, firelight: Bool = false) -> Color {
        Color(hex: hex(thread, firelight: firelight))
    }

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
