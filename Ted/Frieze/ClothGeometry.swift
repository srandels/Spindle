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

    /// The size of one thread, in points.
    var threadSize: CGFloat {
        let extent = layout == .hanging ? viewSize.width : viewSize.height
        return max(extent / CGFloat(layout.across), 0.01)
    }

    /// The view's length along the growth axis.
    var length: CGFloat { layout == .hanging ? viewSize.height : viewSize.width }

    /// Where the growing edge rests. A new cloth starts at the view's leading
    /// edge (the top, for a hanging cloth) and grows until its edge is
    /// nine-tenths of the way along; from then on the cloth moves instead.
    var restingEdge: CGFloat { min(length * 0.9, CGFloat(max(edgePick, 0)) * threadSize) }

    /// The position along the growth axis of the start of `pick`.
    func position(ofPick pick: Double) -> CGFloat {
        restingEdge - CGFloat(edgePick - pick - lookBack) * threadSize
    }

    /// The pick lying at a position along the growth axis.
    func pick(atPosition position: CGFloat) -> Double {
        edgePick - lookBack - Double((restingEdge - position) / threadSize)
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
        case .hanging: return CGPoint(x: point.x / threadSize, y: pick(atPosition: point.y))
        case .frieze: return CGPoint(x: pick(atPosition: point.x), y: point.y / threadSize)
        }
    }

    /// The view rectangle of a rectangle given in cloth coordinates.
    func viewRect(x: Double, y: Double, width: Double, height: Double) -> CGRect {
        switch layout {
        case .hanging:
            return CGRect(x: CGFloat(x) * threadSize, y: position(ofPick: y), width: CGFloat(width) * threadSize, height: CGFloat(height) * threadSize)
        case .frieze:
            return CGRect(x: position(ofPick: x), y: CGFloat(y) * threadSize, width: CGFloat(width) * threadSize, height: CGFloat(height) * threadSize)
        }
    }

    /// How far a drag of `translation` moves along the growth axis, in picks.
    func picks(forDrag translation: CGSize) -> Double {
        Double((layout == .hanging ? translation.height : translation.width) / threadSize)
    }
}
