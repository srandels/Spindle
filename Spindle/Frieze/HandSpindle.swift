import LoomKit

/// The spindle that carries the weft, drawn thread by thread like everything
/// else on the cloth: a wooden shaft with a notch at its tip, a cop of wound
/// thread, and a clay whorl.
///
/// `x` runs along the shaft and `y` across it, both in threads from the middle.
enum HandSpindle {
    static let halfLength = 21
    static let halfWidth = 5
    /// How many steps the winding takes to come round to where it began.
    static let turn = 4

    /// The thread at a place, or nil where there is nothing. `winding` turns
    /// the cop on its shaft.
    static func thread(x: Int, y: Int, winding: Int) -> ThreadColor? {
        guard abs(x) <= halfLength, abs(y) <= halfWidth else { return nil }
        // The whorl: a clay disc seen edge on, banded with red.
        switch x {
        case 11, 14: if abs(y) <= 4 { return .clay }
        case 12, 13: if abs(y) <= 5 { return abs(y) <= 3 ? .red : .clay }
        default: break
        }
        // The cop: fullest near the whorl, drawn out towards the tip.
        if x >= -13, x <= 9, abs(y) <= copHalfWidth(x) {
            let place = (x + y + winding) % turn
            return (place + turn) % turn < turn - 1 ? .slip : .glaze
        }
        // The notch that holds the thread at the tip.
        if x == -halfLength + 1, y == -1 { return .clay }
        return y == 0 ? .clay : nil
    }

    /// Firelight trades clay for glaze on the cloth, figures for ground. The
    /// spindle is not woven, so it is traded back: the wood stays the colour of wood.
    static func byFirelight(_ thread: ThreadColor) -> ThreadColor {
        switch thread {
        case .clay: return .glaze
        case .glaze: return .clay
        default: return thread
        }
    }

    private static func copHalfWidth(_ x: Int) -> Int {
        switch x {
        case ..<(-11): return 1
        case ..<(-7): return 2
        case ..<(-2): return 3
        case ..<7: return 4
        case 7...8: return 3
        default: return 2
        }
    }
}
