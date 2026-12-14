import CoreGraphics
import LoomKit

/// Where the cloth lies in a view. The cloth grows along one axis (down for a
/// hanging cloth, right for a frieze) and fills the view across the other.
struct ClothGeometry: Equatable {
    var layout: Layout
    var viewSize: CGSize
    /// The pick shown at the resting edge position.
    var edgePick: Double
    /// Picks the listener has dragged back; 0 at rest.
    var lookBack: Double
    /// Less than a pixel: moves the cloth so that its first thread starts on a
    /// whole pixel. See `aligned(to:)`.
    private(set) var nudge: CGFloat = 0
    private var marginNudge: CGFloat = 0

    init(layout: Layout, viewSize: CGSize, edgePick: Double, lookBack: Double) {
        self.layout = layout
        self.viewSize = viewSize
        self.edgePick = edgePick
        self.lookBack = lookBack
    }

    /// The same cloth on whole pixels, so that drawn cloth is copied to the
    /// screen as it is and neither blurs nor shimmers as it moves.
    func aligned(to scale: CGFloat) -> ClothGeometry {
        var moved = self
        moved.nudge = 0
        let start = moved.position(ofPick: 0)
        moved.nudge = (start * scale).rounded() / scale - start
        moved.marginNudge = 0
        let side = moved.margin
        moved.marginNudge = (side * scale).rounded() / scale - side
        return moved
    }

    /// The view's length across the growth axis.
    private var breadth: CGFloat { layout == .hanging ? viewSize.width : viewSize.height }

    /// The fewest picks the view may show. A hanging cloth on a screen turned
    /// on its side would otherwise be so large that no figure fitted.
    private var fewestPicks: CGFloat { layout == .hanging ? 170 : 200 }

    /// The size of one thread, in points.
    var threadSize: CGFloat {
        max(min(breadth / CGFloat(layout.across), length / fewestPicks), 0.01)
    }

    /// The bare margin on either side of a cloth narrower than the view.
    var margin: CGFloat {
        let spare = (breadth - CGFloat(layout.across) * threadSize) / 2
        return spare > 0.5 ? spare + marginNudge : 0
    }

    /// The view's length along the growth axis.
    var length: CGFloat { layout == .hanging ? viewSize.height : viewSize.width }

    /// Where the growing edge rests. A new cloth starts at the view's leading
    /// edge (the top, for a hanging cloth) and grows until its edge is
    /// nine-tenths of the way along; from then on the cloth moves instead.
    var restingEdge: CGFloat { min(length * 0.9, CGFloat(max(edgePick, 0)) * threadSize) }

    /// The position along the growth axis of the start of `pick`.
    func position(ofPick pick: Double) -> CGFloat {
        restingEdge - CGFloat(edgePick - pick - lookBack) * threadSize + nudge
    }

    /// The pick lying at a position along the growth axis.
    func pick(atPosition position: CGFloat) -> Double {
        edgePick - lookBack - Double((restingEdge + nudge - position) / threadSize)
    }

    /// The first and last picks that can be seen.
    var visiblePicks: ClosedRange<Int> {
        let first = Int(pick(atPosition: 0).rounded(.down))
        let last = Int(pick(atPosition: length).rounded(.up))
        return min(first, last)...max(first, last)
    }

    /// A point of the view in the cloth's own coordinates, as regions use
    /// them: for a hanging cloth x is the thread across and y the pick; for a
    /// frieze x is the pick and y the thread across.
    func clothPoint(_ point: CGPoint) -> CGPoint {
        switch layout {
        case .hanging: return CGPoint(x: (point.x - margin) / threadSize, y: pick(atPosition: point.y))
        case .frieze: return CGPoint(x: pick(atPosition: point.x), y: (point.y - margin) / threadSize)
        }
    }

    /// The view rectangle of a rectangle given in cloth coordinates.
    func viewRect(x: Double, y: Double, width: Double, height: Double) -> CGRect {
        switch layout {
        case .hanging:
            return CGRect(x: margin + CGFloat(x) * threadSize, y: position(ofPick: y), width: CGFloat(width) * threadSize, height: CGFloat(height) * threadSize)
        case .frieze:
            return CGRect(x: position(ofPick: x), y: margin + CGFloat(y) * threadSize, width: CGFloat(width) * threadSize, height: CGFloat(height) * threadSize)
        }
    }

    /// How far a drag of `translation` moves along the growth axis, in picks.
    func picks(forDrag translation: CGSize) -> Double {
        Double((layout == .hanging ? translation.height : translation.width) / threadSize)
    }
}
