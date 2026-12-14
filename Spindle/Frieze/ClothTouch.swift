import CoreGraphics
import LoomKit

/// One actor's place in the cloth: which scene, and which of its regions.
struct RegionID: Hashable {
    let scene: Int
    let region: Int
}

enum TouchEvent: Equatable {
    case enteredRegion(RegionID)
    case crossedRegionEdge(RegionID)
}

/// What touching the cloth does: figures glow under a finger, the weave
/// ripples, and a drag along the cloth looks back at what was woven. It never
/// changes what is woven and knows nothing of the narration.
struct ClothTouchModel {
    /// Picks dragged back; 0 at rest.
    var lookBack: Double = 0
    var glow: [RegionID: Double] = [:]
    /// Fingers down now, in view coordinates.
    var touches: [CGPoint] = []
    /// By firelight the cloth is for looking at with tired eyes: no glow, no
    /// ripple, no haptics. Looking back still works.
    var firelight = false

    private var inside: Set<RegionID> = []
    private var fading: [(point: CGPoint, age: Double)] = []
    private var dragging = false
    private var returnFrom: Double = 0
    private var returnElapsed: Double = 0

    static let glowSeconds = 2.0
    static let returnSeconds = 3.0
    static let rippleSeconds = 0.9

    /// Fingers moved, landed or lifted. Returns what a haptic might answer.
    mutating func touchesChanged(_ points: [CGPoint], geometry: ClothGeometry, scenes: [WovenScene]) -> [TouchEvent] {
        if !firelight {
            // A finger that lifted leaves a ripple that dies away.
            for old in touches where !points.contains(where: { hypot($0.x - old.x, $0.y - old.y) < 44 }) {
                fading.append((point: old, age: 0))
            }
            if fading.count > 4 { fading.removeFirst(fading.count - 4) }
        }
        touches = points
        guard !firelight else {
            inside = []
            return []
        }
        var now: Set<RegionID> = []
        for point in points {
            let p = geometry.clothPoint(point)
            for scene in scenes {
                for (i, r) in scene.regions.enumerated()
                where p.x >= CGFloat(r.x) && p.x < CGFloat(r.x + r.width) && p.y >= CGFloat(r.y) && p.y < CGFloat(r.y + r.height) {
                    now.insert(RegionID(scene: scene.index, region: i))
                }
            }
        }
        var events: [TouchEvent] = []
        for id in now.subtracting(inside).sorted(by: { ($0.scene, $0.region) < ($1.scene, $1.region) }) {
            glow[id] = 1
            events.append(.enteredRegion(id))
        }
        // Lifting a finger is not crossing an edge; sliding off is.
        if !points.isEmpty {
            for id in inside.subtracting(now).sorted(by: { ($0.scene, $0.region) < ($1.scene, $1.region) }) {
                events.append(.crossedRegionEdge(id))
            }
        }
        for id in now { glow[id] = 1 }
        inside = now
        return events
    }

    mutating func dragged(byPicks picks: Double, maxLookBack: Double) {
        dragging = true
        lookBack = min(max(lookBack + picks, 0), max(maxLookBack, 0))
    }

    mutating func released() {
        dragging = false
        returnFrom = lookBack
        returnElapsed = 0
    }

    /// Moves time on: glow fades over two seconds, a lifted finger's ripple
    /// over nine tenths of one, and the cloth eases home over three.
    mutating func step(dt: Double) {
        guard dt > 0 else { return }
        for (id, value) in glow where !inside.contains(id) {
            let next = value - dt / ClothTouchModel.glowSeconds
            glow[id] = next > 0 ? next : nil
        }
        var still: [(point: CGPoint, age: Double)] = []
        for ripple in fading where ripple.age + dt < ClothTouchModel.rippleSeconds {
            still.append((point: ripple.point, age: ripple.age + dt))
        }
        fading = still
        if !dragging, lookBack > 0 {
            returnElapsed += dt
            let t = min(returnElapsed / ClothTouchModel.returnSeconds, 1)
            let eased = t * t * (3 - 2 * t)
            lookBack = t >= 1 ? 0 : returnFrom * (1 - eased)
        }
    }

    /// Up to four ripple centres with their strengths, 0…1.
    var ripples: [(point: CGPoint, strength: Double)] {
        guard !firelight else { return [] }
        var all = touches.map { (point: $0, strength: 1.0) }
        all += fading.map { (point: $0.point, strength: 1 - $0.age / ClothTouchModel.rippleSeconds) }
        return Array(all.prefix(4))
    }
}
