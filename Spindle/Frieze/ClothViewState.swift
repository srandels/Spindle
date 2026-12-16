import CoreGraphics
import LoomKit

/// Everything the cloth view needs to draw one frame.
struct ClothViewState {
    var cloth: Cloth
    /// The same cloth woven `Relief.reach` picks further. How a thread looks
    /// depends on picks still to come, so the last ones are drawn from this and
    /// never change afterwards. For drawing only: what lies beyond `cloth` is
    /// never shown. Nil if `cloth` is all there is.
    var ahead: Cloth?
    var scenes: [WovenScene] = []
    var layout: Layout
    var seed: UInt64
    var palette: Palette
    /// Fractional: the last, partial pick is shown fading in.
    var wovenPicks: Double
    /// The pick shown at the resting edge position. It follows `wovenPicks`
    /// softly, so the cloth moves evenly rather than pick by pick.
    var edgePick: Double
    /// Picks the listener has dragged back; 0 at rest.
    var lookBack: Double = 0
    var glow: [RegionID: Double] = [:]
    var ripples: [Ripple] = []
    /// Where the shuttle is across the cloth, 0…1, and how plainly it shows.
    /// It keeps its own unhurried time, however fast the picks are laid.
    var shuttle: Double = 0
    /// True on its way from 0 to 1.
    var shuttleGoesOut = true
    var shuttlePresence: Double = 0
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
