import CoreGraphics
import LoomKit

/// Everything the cloth view needs to draw one frame.
struct ClothViewState {
    var cloth: Cloth
    var scenes: [WovenScene] = []
    var layout: Layout
    var seed: UInt64
    /// Fractional: the last, partial pick is shown as a shuttle pass.
    var wovenPicks: Double
    /// The pick shown at the resting edge position.
    var edgePick: Double
    /// Picks the listener has dragged back; 0 at rest.
    var lookBack: Double = 0
    var glow: [RegionID: Double] = [:]
    var ripples: [(point: CGPoint, strength: Double)] = []
    /// Seconds, for the ripple's motion.
    var time: Double = 0
    /// 0 none … 1 black.
    var dim: Double = 0
    /// False for finished cloth in the Gallery.
    var showsGrowingEdge = true
    var firelight = false

    func geometry(in size: CGSize) -> ClothGeometry {
        ClothGeometry(layout: layout, viewSize: size, edgePick: edgePick, lookBack: lookBack)
    }
}
