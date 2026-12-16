import Foundation
import LoomKit

enum Who: String, CaseIterable, Sendable {
    case odin, thor, loki, frey, sif, sifShorn = "sif-shorn", idun, freyja, dwarf, brokk, sindri
    // Gods, and gods in other clothes.
    case heimdall, tyr, tyrOneHand = "tyr-one-hand", njord, thorLad = "thor-lad", thorBride = "thor-bride", lokiMaid = "loki-maid"
    case skadi, skadiArmed = "skadi-armed", skadiSkis = "skadi-skis", mimir, norn, kvasir, fjalar, galar
    // Giants, and those who pass for something else.
    case giant, giantess, builder, builderGiant = "builder-giant", skrymir, utgardaLoki = "utgarda-loki", thrym, hymir, suttung, baugi, gunnlod
    case logi, hugi, elli
    // People of the farm.
    case thjalfi, roskva, farmer, farmwife
    // People no story names, at their own work.
    case fisher, spinner, weaver, child, harper, smithsBoy = "smiths-boy", shepherd, milkmaid, skier, oldMan = "old-man"

    /// The ones no story names.
    static let neighbours: [Who] = [.fisher, .spinner, .weaver, .child, .harper, .smithsBoy, .shepherd, .milkmaid, .skier, .oldMan]
}

enum Carried: String, CaseIterable, Sendable {
    case hammer, spear, ring, hair, box, apple, staff, horn
    case scythe, whetstone, auger, ribbon, chain, bow, bag, longHorn = "long-horn"
    case lyre, distaff, rod, fish, basket, bucket, crook, tongs
}

/// Gods and smiths as the picture stones and the weavings draw people: in
/// profile, flat, each known by one thing. Almost no god has a sure portrait
/// from the old north, so each is built from what is sure (how men and women
/// were drawn, and what they wore) with the one mark the poems give: Odin's
/// hat, cloak and long beard, Thor's red beard and belt of strength, Loki's
/// curled moustache from the Snaptun stone, Sif's hair, Freyja's feather
/// cloak and broad necklace. Nobody has horns on a helmet, and the dwarves
/// are as tall as anyone: no old source calls them small.
enum Folk {
    private enum Beard { case none, short, full, long, moustache }
    private enum Hair { case cropped, long, knot, toFeet, covered }
    private enum Hat { case none, brim, cap, hood, circlet, helm, flame, veil }

    private struct Garb {
        var build = Build()
        var gown = false
        var tunic: ThreadColor = .glaze, legs: ThreadColor = .red, trim: ThreadColor = .slip
        var hair: ThreadColor = .glaze, hairStyle = Hair.cropped
        var beard = Beard.none, beardWool: ThreadColor = .glaze
        var hat = Hat.none, hatWool: ThreadColor = .glaze
        var cloak: ThreadColor? = nil
        var shawl: ThreadColor? = nil
        var apron: ThreadColor? = nil
        var necklace = false
        var feathers = false
        var shoes: ThreadColor = .glaze
        /// Fur over the shoulders, its edge left ragged.
        var fur: ThreadColor? = nil
        var keys = false, skis = false, oneHand = false
        /// A cloak only to the thigh.
        var shortCloak = false
        /// Degrees an old back bends.
        var stoop = 0.0
    }

    /// The dyes each of them may wear, the first being their own. What tells
    /// them apart in a story is in none of these.
    private static func wardrobe(_ who: Who, _ dye: Int, _ g: inout Garb) {
        func wear(_ sets: [(tunic: ThreadColor, legs: ThreadColor, trim: ThreadColor)]) {
            guard dye > 0, dye <= sets.count else { return }
            (g.tunic, g.legs, g.trim) = sets[dye - 1]
        }
        switch who {
        case .odin: wear([(.slip, .glaze, .red), (.red, .slip, .slip), (.glaze, .red, .slip)])
        case .thor: wear([(.glaze, .slip, .red), (.glaze, .red, .clay), (.glaze, .clay, .slip)])
        case .loki: wear([(.red, .slip, .slip), (.glaze, .slip, .red), (.clay, .red, .red)])
        case .frey: wear([(.slip, .clay, .red), (.clay, .glaze, .slip)])
        case .idun:
            wear([(.glaze, .red, .red), (.clay, .red, .red), (.slip, .red, .glaze)])
            g.apron = [.slip, .red, .glaze, .red][dye]
        case .freyja: wear([(.slip, .glaze, .red), (.red, .glaze, .glaze), (.clay, .glaze, .red)])
        case .dwarf: wear([(.glaze, .slip, .red), (.clay, .glaze, .red), (.glaze, .clay, .slip)])
        case .brokk: wear([(.red, .slip, .slip), (.red, .clay, .glaze)])
        case .sindri: wear([(.glaze, .slip, .red), (.glaze, .clay, .slip)])
        case .heimdall: g.cloak = [.red, .glaze, .slip, .red][dye]
        case .njord:
            wear([(.glaze, .clay, .slip), (.slip, .glaze, .red)])
            g.cloak = [.red, .slip, .red, .glaze][dye]
        case .mimir: wear([(.red, .glaze, .slip), (.slip, .glaze, .glaze)])
        case .norn:
            wear([(.red, .glaze, .slip), (.glaze, .glaze, .slip), (.slip, .glaze, .glaze)])
            g.hatWool = [.slip, .slip, .red, .clay][dye]
        case .kvasir: wear([(.slip, .glaze, .red), (.clay, .glaze, .slip)])
        case .fjalar: wear([(.red, .glaze, .slip), (.red, .clay, .glaze)])
        case .galar: wear([(.glaze, .red, .slip), (.glaze, .clay, .red)])
        case .giant:
            wear([(.red, .slip, .slip), (.slip, .glaze, .red), (.clay, .glaze, .red)])
            g.fur = [.slip, .glaze, .red, .glaze][dye]
        case .giantess:
            wear([(.red, .red, .slip), (.slip, .red, .red), (.clay, .red, .red)])
            g.shawl = [.red, .glaze, .glaze, .red][dye]
        case .utgardaLoki:
            wear([(.slip, .red, .glaze), (.slip, .glaze, .glaze)])
            g.cloak = [.red, .glaze, .red, .glaze][dye]
        case .thrym: wear([(.red, .slip, .glaze), (.red, .clay, .slip)])
        case .suttung: wear([(.glaze, .slip, .red), (.glaze, .clay, .red)])
        case .baugi: wear([(.slip, .glaze, .red), (.slip, .clay, .red)])
        case .gunnlod:
            wear([(.glaze, .glaze, .slip), (.slip, .glaze, .red)])
            g.shawl = [.slip, .slip, .glaze, .slip][dye]
        case .elli:
            wear([(.glaze, .glaze, .red), (.red, .glaze, .slip)])
            g.shawl = [.red, .slip, .glaze, .red][dye]
        case .thjalfi: wear([(.slip, .glaze, .red), (.red, .slip, .slip), (.clay, .red, .red)])
        case .roskva: wear([(.red, .red, .slip), (.clay, .red, .red), (.glaze, .red, .slip)])
        case .farmer:
            wear([(.red, .glaze, .slip), (.slip, .red, .glaze), (.clay, .glaze, .red)])
            (g.hair, g.beardWool) = ([.slip, .glaze, .glaze, .red][dye], [.slip, .glaze, .glaze, .red][dye])
        case .farmwife:
            wear([(.red, .red, .slip), (.slip, .red, .red), (.clay, .red, .glaze)])
            g.apron = [.red, .slip, .glaze, .red][dye]
        case .fisher: wear([(.slip, .glaze, .red), (.clay, .red, .glaze), (.glaze, .clay, .slip)])
        case .spinner:
            wear([(.glaze, .glaze, .slip), (.slip, .glaze, .red), (.clay, .glaze, .red)])
            (g.apron, g.hair) = ([.clay, .slip, .red, .red][dye], [.glaze, .red, .glaze, .slip][dye])
        case .weaver:
            wear([(.red, .glaze, .slip), (.clay, .glaze, .red), (.slip, .glaze, .glaze)])
            (g.apron, g.hair) = ([.red, .slip, .glaze, .red][dye], [.slip, .glaze, .red, .glaze][dye])
        case .child:
            wear([(.slip, .red, .glaze), (.glaze, .slip, .red), (.clay, .red, .red)])
            g.hair = [.slip, .glaze, .red, .glaze][dye]
        case .harper:
            wear([(.red, .glaze, .slip), (.clay, .glaze, .red), (.glaze, .glaze, .slip)])
            g.cloak = [.slip, .glaze, .glaze, .red][dye]
        case .smithsBoy: wear([(.glaze, .red, .slip), (.clay, .glaze, .red), (.glaze, .slip, .red)])
        case .shepherd: wear([(.red, .glaze, .slip), (.clay, .red, .red), (.glaze, .slip, .slip)])
        case .milkmaid:
            wear([(.red, .glaze, .slip), (.glaze, .glaze, .slip), (.clay, .glaze, .red)])
            g.apron = [.glaze, .slip, .red, .red][dye]
        case .skier: wear([(.glaze, .red, .slip), (.slip, .glaze, .red), (.clay, .glaze, .red)])
        case .oldMan: wear([(.glaze, .red, .slip), (.red, .glaze, .slip), (.clay, .glaze, .red)])
        default: break
        }
    }

    /// A little broader, taller or slighter, and for some a short cloak.
    private static func fit(_ g: inout Garb, _ a: Attire) {
        switch a.build {
        case 1: g.build.shoulderHalf += 1; g.build.limb *= 1.05
        case 2: g.build.torso -= 1.2; g.build.limb *= 0.94
        case 3: g.build.torso += 1.2; g.build.shoulderHalf -= 0.5
        default: break
        }
        if a.cape > 0, g.cloak == nil, g.fur == nil, g.shawl == nil, !g.gown {
            g.shortCloak = true
            let choices: [ThreadColor] = [.red, .slip, .glaze, .clay].filter { $0 != g.tunic }
            g.cloak = choices[a.cape - 1]
        }
    }

    /// A head above the gods, and half as broad again.
    private static func huge(_ k: Double = 1) -> Build {
        Build(thigh: 30 * k, shin: 29 * k, torso: 40 * k, upperArm: 20 * k, foreArm: 19 * k, shoulderHalf: 15 * k, limb: 1.5 * k)
    }

    private static func garb(_ who: Who) -> Garb {
        switch who {
        case .odin:
            return Garb(build: Build(torso: 32, shoulderHalf: 10), tunic: .red, legs: .glaze, hair: .clay, beard: .long, beardWool: .clay,
                        hat: .brim, cloak: .glaze)
        case .thor:
            return Garb(build: Build(thigh: 25, shin: 24, torso: 33, upperArm: 16, foreArm: 15, shoulderHalf: 12.5, limb: 1.25),
                        tunic: .glaze, legs: .red, hair: .red, hairStyle: .long, beard: .full, beardWool: .red)
        case .loki:
            return Garb(build: Build(torso: 30, shoulderHalf: 8.5, limb: 0.9), tunic: .red, legs: .glaze, hair: .slip, hairStyle: .knot,
                        beard: .moustache, beardWool: .glaze, shoes: .slip)
        case .frey:
            return Garb(build: Build(shoulderHalf: 10), tunic: .slip, legs: .glaze, trim: .red, hair: .red, hairStyle: .long, beard: .short, beardWool: .red,
                        cloak: .red)
        case .sif:
            return Garb(build: Build(shoulderHalf: 8), gown: true, tunic: .red, trim: .slip, hair: .slip, hairStyle: .toFeet, shawl: .glaze)
        case .sifShorn:
            return Garb(build: Build(shoulderHalf: 8), gown: true, tunic: .red, trim: .slip, hairStyle: .covered, shawl: .glaze)
        case .idun:
            return Garb(build: Build(torso: 29, shoulderHalf: 8), gown: true, tunic: .glaze, trim: .slip, hair: .red, hairStyle: .knot, apron: .slip)
        case .freyja:
            return Garb(build: Build(shoulderHalf: 8.5), gown: true, tunic: .red, trim: .slip, hair: .slip, hairStyle: .knot, cloak: .glaze,
                        necklace: true, feathers: true)
        case .dwarf:
            return Garb(build: Build(thigh: 24, shin: 23, torso: 30, shoulderHalf: 11, limb: 1.12), tunic: .glaze, legs: .glaze, trim: .red,
                        hair: .glaze, beard: .full, beardWool: .glaze, hat: .cap, hatWool: .red, apron: .slip)
        case .brokk:
            return Garb(build: Build(thigh: 24, shin: 23, torso: 30, shoulderHalf: 11.5, limb: 1.15), tunic: .red, legs: .glaze, trim: .glaze,
                        hair: .glaze, beard: .full, beardWool: .glaze, hat: .cap, hatWool: .glaze, apron: .slip)
        case .sindri:
            return Garb(build: Build(thigh: 24, shin: 23, torso: 31, shoulderHalf: 10.5, limb: 1.08), tunic: .glaze, legs: .red, trim: .red,
                        hair: .clay, beard: .long, beardWool: .clay, apron: .slip)
        case .heimdall:
            // The whitest of the gods: undyed wool, and gold hair.
            return Garb(build: Build(shoulderHalf: 10), tunic: .clay, legs: .clay, trim: .red, hair: .slip, hairStyle: .long, beard: .short, beardWool: .slip,
                        cloak: .red)
        case .tyr:
            return Garb(build: Build(torso: 32, shoulderHalf: 11, limb: 1.1), tunic: .slip, legs: .red, trim: .glaze, hairStyle: .long, beard: .full,
                        cloak: .glaze)
        case .tyrOneHand:
            var tyr = garb(.tyr)
            tyr.oneHand = true
            return tyr
        case .njord:
            // Barefoot, since it was his feet that Skadi chose.
            return Garb(build: Build(shoulderHalf: 10), tunic: .glaze, legs: .slip, trim: .red, hair: .clay, hairStyle: .long, beard: .full, beardWool: .clay,
                        cloak: .red, shoes: .clay)
        case .thorLad:
            return Garb(build: Build(thigh: 22, shin: 21, torso: 26, upperArm: 13, foreArm: 12, shoulderHalf: 9), tunic: .glaze, legs: .red, hair: .red)
        case .thorBride:
            return Garb(build: Build(thigh: 25, shin: 24, torso: 33, upperArm: 16, foreArm: 15, shoulderHalf: 12.5, limb: 1.25), gown: true,
                        tunic: .slip, trim: .red, hair: .red, beard: .full, beardWool: .red, hat: .veil, hatWool: .clay, necklace: true, keys: true)
        case .lokiMaid:
            return Garb(build: Build(torso: 30, shoulderHalf: 8.5, limb: 0.9), gown: true, tunic: .red, trim: .slip, hairStyle: .covered,
                        beard: .moustache, beardWool: .glaze, apron: .slip)
        case .skadi:
            return Garb(build: Build(thigh: 27, shin: 26, torso: 32, shoulderHalf: 9), gown: true, tunic: .glaze, trim: .red, hair: .slip, hairStyle: .knot,
                        fur: .red)
        case .skadiArmed:
            var skadi = garb(.skadi)
            skadi.hat = .helm
            return skadi
        case .skadiSkis:
            var skadi = garb(.skadi)
            skadi.gown = false
            skadi.skis = true
            return skadi
        case .mimir:
            return Garb(build: Build(torso: 32, shoulderHalf: 10), gown: true, tunic: .glaze, trim: .slip, hair: .clay, hairStyle: .long, beard: .long,
                        beardWool: .clay, stoop: 6)
        case .norn:
            return Garb(build: Build(shoulderHalf: 8), gown: true, tunic: .glaze, trim: .red, hat: .veil, hatWool: .slip)
        case .kvasir:
            return Garb(build: Build(torso: 32, shoulderHalf: 9), gown: true, tunic: .slip, trim: .glaze, hair: .glaze, hairStyle: .long, beard: .short)
        case .fjalar:
            return Garb(build: Build(thigh: 24, shin: 23, torso: 30, shoulderHalf: 11, limb: 1.12), tunic: .red, legs: .red, trim: .slip,
                        beard: .long, hat: .cap, hatWool: .slip)
        case .galar:
            return Garb(build: Build(thigh: 24, shin: 23, torso: 29, shoulderHalf: 11.5, limb: 1.12), tunic: .glaze, legs: .glaze, trim: .slip,
                        hair: .red, beard: .full, beardWool: .red, hat: .cap, hatWool: .slip)
        case .giant:
            return Garb(build: huge(), tunic: .glaze, legs: .red, trim: .red, hairStyle: .long, beard: .full, fur: .slip)
        case .giantess:
            return Garb(build: huge(0.96), gown: true, tunic: .glaze, trim: .slip, hairStyle: .knot, shawl: .red, necklace: true)
        case .builder:
            return Garb(build: Build(thigh: 27, shin: 26, torso: 34, upperArm: 16.5, foreArm: 15.5, shoulderHalf: 12.5, limb: 1.25), tunic: .red,
                        legs: .glaze, trim: .glaze, beard: .full, hat: .hood, hatWool: .glaze, apron: .slip)
        case .builderGiant:
            return Garb(build: huge(), tunic: .red, legs: .glaze, trim: .glaze, hairStyle: .long, beard: .full, apron: .slip)
        case .skrymir:
            return Garb(build: huge(), tunic: .red, legs: .glaze, trim: .slip, hair: .glaze, hairStyle: .long, beard: .long, fur: .slip)
        case .utgardaLoki:
            return Garb(build: huge(0.98), tunic: .slip, legs: .glaze, trim: .red, hairStyle: .long, beard: .long, hat: .circlet, hatWool: .slip, cloak: .red)
        case .thrym:
            return Garb(build: huge(0.97), tunic: .red, legs: .glaze, trim: .slip, hair: .slip, hairStyle: .long, beard: .full, beardWool: .slip,
                        hat: .circlet, hatWool: .red, fur: .glaze)
        case .hymir:
            return Garb(build: huge(0.97), tunic: .glaze, legs: .glaze, trim: .slip, hair: .clay, beard: .long, beardWool: .clay, hat: .hood, hatWool: .red)
        case .suttung:
            return Garb(build: huge(), tunic: .glaze, legs: .glaze, trim: .slip, hair: .red, hairStyle: .long, beard: .long, beardWool: .red)
        case .baugi:
            return Garb(build: huge(0.96), tunic: .slip, legs: .red, trim: .glaze, hair: .red, beard: .full, beardWool: .red)
        case .gunnlod:
            return Garb(build: Build(thigh: 28, shin: 27, torso: 34, upperArm: 16, foreArm: 15, shoulderHalf: 9.5), gown: true, tunic: .red, trim: .slip,
                        hair: .red, hairStyle: .knot, shawl: .slip)
        case .logi:
            // Wildfire, in the shape of a man.
            return Garb(build: Build(shoulderHalf: 9), tunic: .red, legs: .red, trim: .slip, hat: .flame, hatWool: .red, shoes: .red)
        case .hugi:
            // A thought, in the shape of a boy: no colour in him at all.
            return Garb(build: Build(thigh: 25, shin: 25, torso: 27, shoulderHalf: 8, limb: 0.85), tunic: .clay, legs: .clay, trim: .glaze,
                        hair: .clay, hairStyle: .long, shoes: .clay)
        case .elli:
            return Garb(build: Build(thigh: 25, shin: 24, torso: 29, shoulderHalf: 8), gown: true, tunic: .glaze, trim: .slip, hairStyle: .covered,
                        shawl: .red, stoop: 20)
        case .thjalfi:
            return Garb(build: Build(thigh: 24, shin: 24, torso: 26, upperArm: 13.5, foreArm: 12.5, shoulderHalf: 8, limb: 0.9), tunic: .slip, legs: .red,
                        trim: .glaze)
        case .roskva:
            return Garb(build: Build(thigh: 23, shin: 22, torso: 26, upperArm: 13, foreArm: 12, shoulderHalf: 7.5, limb: 0.9), gown: true, tunic: .slip,
                        trim: .red, hairStyle: .knot)
        case .farmer:
            return Garb(build: Build(shoulderHalf: 9.5), tunic: .glaze, legs: .slip, trim: .red, hair: .slip, beard: .short, beardWool: .slip)
        case .farmwife:
            return Garb(build: Build(shoulderHalf: 8.5), gown: true, tunic: .glaze, trim: .red, hairStyle: .covered, apron: .red)
        case .fisher:
            return Garb(build: Build(shoulderHalf: 10, limb: 1.05), tunic: .clay, legs: .glaze, trim: .red, beard: .full, hat: .hood, hatWool: .red)
        case .spinner:
            return Garb(build: Build(shoulderHalf: 8.5), gown: true, tunic: .red, trim: .slip, hair: .glaze, hairStyle: .knot, apron: .clay)
        case .weaver:
            return Garb(build: Build(shoulderHalf: 8.2), gown: true, tunic: .glaze, trim: .slip, hair: .slip, hairStyle: .knot, apron: .red)
        case .child:
            return Garb(build: Build(thigh: 15, shin: 14, torso: 20, upperArm: 9.5, foreArm: 9, shoulderHalf: 6.6, limb: 0.82), tunic: .red, legs: .glaze,
                        hair: .slip)
        case .harper:
            return Garb(build: Build(torso: 32, shoulderHalf: 9.5), gown: true, tunic: .glaze, trim: .red, hair: .clay, hairStyle: .long, beard: .long, beardWool: .clay,
                        cloak: .slip)
        case .smithsBoy:
            return Garb(build: Build(thigh: 20, shin: 19, torso: 25, upperArm: 12.5, foreArm: 11.5, shoulderHalf: 8.4, limb: 0.95), tunic: .red, legs: .glaze,
                        trim: .glaze, hair: .glaze, apron: .slip)
        case .shepherd:
            return Garb(build: Build(shoulderHalf: 9), tunic: .slip, legs: .glaze, trim: .red, beard: .short, hat: .hood, hatWool: .glaze)
        case .milkmaid:
            return Garb(build: Build(shoulderHalf: 8), gown: true, tunic: .slip, trim: .red, hair: .red, hairStyle: .knot, apron: .glaze)
        case .skier:
            return Garb(build: Build(shoulderHalf: 9), tunic: .red, legs: .slip, trim: .slip, hat: .cap, hatWool: .glaze, skis: true)
        case .oldMan:
            return Garb(build: Build(thigh: 24, shin: 23, torso: 30, shoulderHalf: 8.5), tunic: .slip, legs: .glaze, trim: .red, hair: .clay, beard: .long, beardWool: .clay,
                        stoop: 10)
        }
    }

    static func draw(_ who: Who, pose requested: Pose, holds: Carried?, tonight: Look = .plain, rng: inout SeededRandom) -> Drawing {
        let attire = Attire(who, tonight)
        var look = garb(who)
        wardrobe(who, attire.dye, &look)
        fit(&look, attire)
        look.build.torso += rng.double(in: -0.5...0.5)
        var pose = requested
        if look.stoop != 0 {
            pose.lean += look.stoop
            pose.headTilt -= look.stoop * 0.4
        }
        let b = Skeleton(pose: pose, build: look.build)
        let up = b.up, fwd = b.forward, hip = b.hip, waist = b.waist, shoulder = b.shoulder
        let sh = look.build.shoulderHalf, limb = look.build.limb
        func head(_ x: Double, _ y: Double) -> Point { b.head(x, y) }
        /// Edged in woad if the wool is pale.
        func edge(_ c: ThreadColor) -> ThreadColor { c == .slip || c == .clay ? .glaze : .clay }

        /// The wool a pattern is worked in: one that shows on the cloth under it.
        let workWool: ThreadColor = look.tunic == .glaze ? [.slip, .clay][attire.workWool] : look.tunic == .red ? [.slip, .clay][attire.workWool] : [.red, .glaze][attire.workWool]

        var k = Wool()
        /// Undyed cloth needs its edge run round every corner to show on
        /// undyed linen. Those first drawn without keep the look they had.
        let edged = attire.dye > 0 || Who.neighbours.contains(who)
        func cloth(_ shapes: [Shape], _ c: ThreadColor) {
            if c == .clay, edged { k.cut(shapes, c, edge: .glaze) } else { k.form(shapes, c, edge: edge(c)) }
        }

        // Something to sit on: a bench for most, and for Odin a high seat
        // with a carved post behind.
        if b.isSeated {
            let y = hip.y + 7.5
            k.form([poly([(hip.x - 11, y), (hip.x + 13, y), (hip.x + 13, y + 3.4), (hip.x - 11, y + 3.4)]),
                    poly([(hip.x - 9, y + 3), (hip.x - 6, y + 3), (hip.x - 6, 0), (hip.x - 9, 0)]),
                    poly([(hip.x + 8, y + 3), (hip.x + 11, y + 3), (hip.x + 11, 0), (hip.x + 8, 0)])], .glaze)
            k.line([(hip.x - 8, y + 1.7), (hip.x + 10, y + 1.7)], 1, .slip)
            if who == .odin {
                k.form([poly([(hip.x - 15, 0), (hip.x - 11, 0), (hip.x - 11, y - 34), (hip.x - 15, y - 34)])], .glaze)
                k.form([cap(hip.x - 13, y - 34, hip.x - 8, y - 42, 2.4, 1.6)], .red)
                k.dot(hip.x - 13, y - 22, 1.1, .slip)
                k.dot(hip.x - 13, y - 10, 1.1, .slip)
            }
        }

        func arm(front: Bool) {
            let (s, e, wr, h) = front ? (b.frontShoulder, b.frontElbow, b.frontWrist, b.frontHand) : (b.backShoulder, b.backElbow, b.backWrist, b.backHand)
            k.form([cap(s, e, 3.7 * limb, 3.1 * limb), cap(e, wr, 3.1 * limb, 2.3 * limb)], look.tunic, edge: edge(look.tunic))
            k.line([e.lerp(wr, 0.78) + P(-2.4, 0.6), e.lerp(wr, 0.78) + P(2.4, -0.6)], 1.3, look.trim == look.tunic ? .clay : look.trim)
            k.form([.ellipse(center: h, rx: 2.5 * limb, ry: 2.5 * limb, rotation: 0)], .glaze)
        }

        func leg(front: Bool) {
            let (knee, ankle, toe) = front ? (b.frontKnee, b.frontAnkle, b.frontToe) : (b.backKnee, b.backAnkle, b.backToe)
            // A shoe with a pointed toe.
            k.form([cap(ankle, toe, 2.4, 1.5), .polygon([toe + P(0, -1.6), toe + P(4, 0.6), toe + P(0, 1.6)])], look.shoes, edge: edge(look.shoes))
            if look.gown { return }
            // Wide trousers gathered below the knee, as the Gotland stones cut them.
            let gather = knee.lerp(ankle, 0.62)
            k.form([cap(gather, ankle, 2.6 * limb, 2.1 * limb)], look.legs, edge: edge(look.legs))
            k.form([cap(hip, knee, 7.0 * limb, 6.6 * limb), cap(knee, gather, 6.6 * limb, 4.6 * limb)], look.legs, edge: edge(look.legs))
            switch attire.legs {
            case 1:
                // Bands wound from the ankle to the gather, over plain trousers.
                for t in [0.3, 0.62, 0.94] { let c = gather.lerp(ankle, t); k.line([c + P(-2.6, 1), c + P(2.6, -1)], 1, edge(look.legs)) }
                k.line([hip.lerp(knee, 0.35) + P(1.5, 0), knee + P(1.2, 0), gather + P(0.4, -2)], 1, edge(look.legs))
            case 2:
                // Trousers of striped wool.
                let wool: ThreadColor = look.legs == .slip || look.legs == .clay ? .red : .slip
                for t in [0.5, 0.8] { let c = hip.lerp(knee, t), a = knee - hip, n = P(-a.y, a.x) * (5.6 * limb / 26); k.line([c + n, c - n], 1.6, wool) }
                let c = knee.lerp(gather, 0.5)
                k.line([c + P(-4.4 * limb, 0), c + P(4.4 * limb, 0)], 1.6, wool)
            default:
                k.line([hip.lerp(knee, 0.35) + P(1.5, 0), knee + P(1.2, 0), gather + P(0.4, -2)], 1, edge(look.legs))
            }
            k.line([gather + P(-3.6, 0), gather + P(3.6, 0)], 1.4, look.trim)
        }

        arm(front: false)

        // A cloak hangs behind, from the shoulders to the calf.
        if let cloak = look.cloak {
            let low = hip + P(-12, 0) + up * -22, lowFront = hip + P(-2, 0) + up * -26
            let lowShort = (hip + P(-14.5, 0) + up * -5, hip + P(-4, 0) + up * -11)
            let shape = look.shortCloak
                ? Shape.polygon([shoulder + fwd * (sh * 0.5) + up * 3, shoulder + fwd * -(sh + 0.5) + up * 1.5, waist + fwd * -(sh + 1.5) + up * 6, lowShort.0, lowShort.1, waist + fwd * 2])
                : Shape.polygon([shoulder + fwd * (sh * 0.5) + up * 2.5, shoulder + fwd * -(sh + 3) + up * 1.5, waist + fwd * -(sh + 6), low, lowFront, waist + fwd * 2])
            cloth([shape], cloak)
            let cloakWork: ThreadColor = cloak == .slip || cloak == .clay ? .glaze : .slip
            if look.shortCloak {
                k.line([lowShort.0 + P(1, -1.5), lowShort.1 + P(-1, -1.5)], 1.4, cloakWork)
            } else if look.feathers, attire.hair > 1 {
                // The same feathers, long ones, lying over each other down the back.
                for row in 0..<3 {
                    let t = 0.16 + Double(row) * 0.3
                    let a = (shoulder + fwd * -(sh + 1)).lerp(low + P(2, -2), t), z = (shoulder + fwd * 1).lerp(lowFront + P(-2, -3), t)
                    for i in 0..<3 {
                        let c = a.lerp(z, (Double(i) + 0.5) / 3)
                        k.line([c + P(-2.2, 0), c + P(-1.6, 6), c + P(0, 8), c + P(1.6, 6), c + P(2.2, 0)], 1, .slip)
                        k.line([c + P(0, 1), c + P(0, 5)], 1, attire.hair == 2 ? .red : .slip)
                    }
                }
            } else if look.feathers {
                // Freyja's cloak of falcon feathers: rows of small pale barbs.
                for row in 0..<5 {
                    let t = 0.12 + Double(row) * 0.19
                    let a = (shoulder + fwd * -(sh + 1)).lerp(low + P(2, -2), t), z = (shoulder + fwd * 1).lerp(lowFront + P(-2, -3), t)
                    for i in 0..<4 {
                        let c = a.lerp(z, (Double(i) + 0.5) / 4)
                        k.line([c + P(-1.8, -1.4), c + P(0, 1.2), c + P(1.8, -1.4)], 1.2, .slip)
                    }
                }
                k.line([low + P(0, 1), lowFront + P(0, 1)], 1.4, .slip)
            } else {
                k.line([low + P(1, -1.5), lowFront + P(-1, -1.5)], 1.4, cloakWork)
                if attire.cloak != .plain, case .polygon(let outline) = shape {
                    k.work(attire.cloak, in: outline, origin: waist + fwd * -6, up: (shoulder + fwd * -6 - low) * (1 / 60.0), cloakWork)
                }
            }
        }

        leg(front: false)
        leg(front: true)

        if look.skis {
            // A long ski under each foot, turned up at the toe.
            for (ankle, y) in [(b.backAnkle, 0.4), (b.frontAnkle, 2.6)] {
                k.form([.line([P(ankle.x - 30, y), P(ankle.x + 27, y), P(ankle.x + 34, y - 3), P(ankle.x + 39, y - 9)], width: 2.6)], .glaze)
            }
        }

        // The body: a tunic flaring to the thigh, or a gown that trails behind.
        let chest = Shape.polygon([shoulder + fwd * -sh, shoulder + fwd * sh + up * -1, waist + fwd * 6.2, waist + fwd * -6.2])
        let yoke = Shape.ellipse(center: shoulder + up * -1.5, rx: sh, ry: 3.4, rotation: pose.lean)
        if look.gown {
            let fA = b.frontAnkle, bA = b.backAnkle, fK = b.frontKnee, bK = b.backKnee
            let back = min(fA.x, bA.x), front = max(fA.x, bA.x)
            var pts = [waist + fwd * 6.2, waist + fwd * -6.2, hip + P(-8, 0), hip + P(8, 0)]
            for knee in [fK, bK] { pts += [knee + P(6, -4), knee + P(6, 4), knee + P(-6, 4), knee + P(-6, -4)] }
            pts += [P(front + 5.5, -1), P(back - 5, -1)]
            // The train, drawn out behind along the ground.
            let train = Shape.polygon([hip + P(-7, 2), P(back - 4, -14), P(back - 19, -0.6), P(back - 2, -0.6)])
            let skirt = hull(pts)
            cloth([chest, yoke, .polygon(skirt), train], look.tunic)
            let bodice = [shoulder + fwd * -sh, shoulder + fwd * sh + up * -1, waist + fwd * 6.2, waist + fwd * -6.2]
            k.work(attire.work, in: skirt, origin: waist, up: P(0, -1), workWool, reach: 90)
            k.work(attire.work, in: bodice, origin: waist, up: up, workWool)
            // Bare cloth behind a worked hem, so that the two do not run together.
            if attire.hem != .line, attire.work != .plain { k.line([P(back - 11, -4.4), P(front + 3.6, -4.4)], 6.4, look.tunic) }
            k.hem(attire.hem, P(back - 16 + (attire.hem == .line ? 0 : 3), -2.4), P(front + 4.5, -2.4), rise: P(0, -1), look.trim == look.tunic ? .clay : look.trim, on: look.tunic)
            if attire.work == .plain { for t in [0.3, 0.62] {
                let top = hip + P((t - 0.5) * 10, 4), end = P(back - 4 + (front - back + 8) * t, -5)
                k.line([top, top.lerp(end, 0.5) + P(((fK.x + bK.x) / 2 - hip.x) * 0.5, 0), end], 1, .clay)
            } }
            if let apron = look.apron {
                // The front panel of a strap dress, hung from two brooches.
                let a = shoulder + fwd * (sh - 3.5) + up * -6, z = (hip + P(7, 0)).lerp(P(front + 4, -3), 0.72)
                let panel = [a + fwd * -3.4, a + fwd * 2.2, z + P(1.5, 0), z + P(-5.5, 0)]
                if apron == .clay { k.cut([.polygon(panel)], apron, edge: .glaze) } else { k.form([.polygon(panel)], apron, edge: .glaze) }
                if attire.shawl != .plain { k.work(attire.shawl == .checks ? .bars : attire.shawl, in: panel, origin: a, up: (a - z) * (1 / max(1, z.y - a.y)), apron == .red ? .slip : .red) }
                k.dot(a + fwd * -0.6 + up * 1, 1.3, apron == .red ? .slip : .red)
            }
        } else {
            let hemBack = hip + fwd * -9.5 + up * -12, hemFront = hip + fwd * 9.5 + up * -12
            cloth([chest, yoke, .polygon([waist + fwd * 6.2, waist + fwd * -6.2, hemBack, hemFront])], look.tunic)
            let body = [shoulder + fwd * -sh, shoulder + fwd * sh + up * -1, waist + fwd * 6.2, waist + fwd * -6.2], skirt = [waist + fwd * 6.2, waist + fwd * -6.2, hemBack, hemFront]
            k.work(attire.work, in: body, origin: waist, up: up, workWool)
            k.work(attire.work, in: skirt, origin: waist, up: up, workWool)
            if attire.hem != .line, attire.work != .plain { k.line([hemBack + up * 4 + fwd * 3, hemFront + up * 4 + fwd * -3], 6, look.tunic) }
            k.hem(attire.hem, hemBack + up * 2.2 + fwd * 1, hemFront + up * 2.2 + fwd * -1, rise: up, look.trim == look.tunic ? .clay : look.trim, on: look.tunic)
            if let apron = look.apron {
                // A smith's leather apron.
                let a = shoulder + fwd * (sh - 5) + up * -9
                k.form([.polygon([a + fwd * -3, a + fwd * 4.5, hemFront + up * -5 + fwd * -1, hemFront + up * -5 + fwd * -9])], apron, edge: .glaze)
                if attire.hat == 1 { k.line([a + fwd * -1 + up * -12, a + fwd * 5 + up * -12], 1.2, .red) }
                if attire.hat == 2 { k.dot(a + fwd * 2 + up * -13, 1.6, .glaze) }
            }
        }
        // The belt. Thor's is his belt of strength, broad and gold.
        let beltWool: ThreadColor = look.tunic == .slip ? .red : .slip
        k.line([waist + fwd * -6 + up * 0.5, waist + fwd * 6 + up * 0.5], who == .thor ? 3.6 : 2, beltWool)
        if who == .thor { k.dot(waist + fwd * 4 + up * 0.5, 1.5, .red) }

        if let shawl = look.shawl {
            let wrap = [shoulder + fwd * (sh + 1) + up * 2.5, shoulder + fwd * -(sh + 2) + up * 2.5, waist + fwd * -8.5 + up * -3, waist + fwd * 2 + up * 6]
            k.form([.polygon(wrap)], shawl, edge: edge(shawl))
            k.work(attire.shawl, in: wrap, origin: shoulder, up: up, shawl == .slip || shawl == .clay ? .red : .slip)
            k.dot(shoulder + fwd * 2.5 + up * -6.5, 1.4, .slip)
        }
        if look.keys {
            // A housewife's keys, hung from the belt.
            let a = waist + fwd * 3
            k.line([a, a + P(1, 13)], 1, .glaze)
            for (dx, dy) in [(-2.5, 13.0), (1.5, 15.5), (5.0, 12.5)] {
                k.line([a, a + P(dx, dy)], 1, .glaze)
                k.dot(a + P(dx, dy), 1.8, .glaze)
            }
        }
        if let fur = look.fur {
            let s = look.build.shoulderHalf
            var edge = [shoulder + fwd * (s + 1.5) + up * 3, shoulder + up * 5.5, shoulder + fwd * -(s + 2.5) + up * 2.5]
            // Down the back, then ragged along the bottom to the front.
            let n = 8
            for i in 0...n {
                let t = Double(i) / Double(n)
                edge.append(shoulder + fwd * (-(s + 4) + (2 * s + 6) * t) + up * ((i % 2 == 0 ? -14.5 : -10.5) + 4 * t))
            }
            k.form([.polygon(edge)], fur, edge: fur == .glaze ? .clay : .glaze)
            for i in 0..<4 {
                let c = shoulder + fwd * (-s + 1 + Double(i) * s * 0.55) + up * (i % 2 == 0 ? -3.5 : -6.5)
                k.line([c, c + up * -2.6], 1.2, fur == .glaze ? .slip : .glaze)
            }
        }
        if look.necklace {
            // Freyja's necklace, row on row, as on the pendant from Aska.
            for (i, r) in [5.5, 8.6, 11.6].enumerated() {
                let c = shoulder + fwd * 2.6 + up * 1
                k.line(arcPts(c.x, c.y, r * 0.8, r, from: 60, to: 210, steps: 10), 1.9, i == 1 ? .red : .slip)
            }
        }

        if !look.necklace, attire.beads > 0, look.gown, look.fur == nil {
            // A string of beads between two brooches, and perhaps a second below it.
            for (row, sag) in [6.0, 10.5].prefix(attire.beads).enumerated() {
                let a = shoulder + fwd * (sh - 2) + up * -3.5, z = shoulder + fwd * -(sh - 5) + up * -3.5
                for i in 0...5 {
                    let t = Double(i) / 5, c = a.lerp(z, t) + up * (-sag * 4 * t * (1 - t))
                    k.dot(c, 1.15, look.tunic == .slip ? (i + row) % 2 == 0 ? .red : .glaze : look.tunic == .clay ? .red : (i + row) % 3 == 2 ? .clay : .slip)
                }
                if row == 0 { for p in [a, z] { k.dot(p, 1.9, look.tunic == .slip ? .glaze : .slip) } }
            }
        }
        if look.cloak != nil, !look.feathers, !look.necklace, attire.brooch > 0 {
            // The pin that holds the cloak: a disc, or a ring open at one side.
            let c = shoulder + fwd * (sh * 0.45) + up * -2.5
            k.dot(c, 2.9, .glaze)
            k.dot(c, 2.0, .slip)
            if attire.brooch == 2 { k.dot(c, 1, .red); k.line([c + up * 3.4, c + up * -5], 1, .slip) }
        }

        // Neck and head.
        k.form([cap(shoulder + up * 1, b.neckTop, 3.0 * limb, 2.6 * limb),
                .ellipse(center: head(0.5, 0), rx: 6.3, ry: 6.9, rotation: b.headAngle),
                .polygon([head(5.4, -1.8), head(9.0, 1.2), head(5.4, 3.0)])], .glaze)
        k.dot(head(3.4, -1.0), 1.05, .clay)

        let crown = [head(4.4, -6.6), head(0, -8.4), head(-5.4, -7.0), head(-8.0, -2), head(-8.0, 4.4), head(-4.6, 6.4), head(-4.0, -0.4), head(1.0, -4.2)]
        switch look.hairStyle {
        case .cropped:
            k.form([.polygon(crown)], look.hair, edge: edge(look.hair))
            if attire.hair == 2, look.hat == .none { k.form([.ellipse(center: head(-4.4, -9.2), rx: 2.8, ry: 2.6, rotation: 0)], look.hair, edge: edge(look.hair)) }
            if attire.hair == 3, look.hat == .none { k.form([cap(head(-7.4, 2), head(-9.4, 8), 2.2, 1.2)], look.hair, edge: edge(look.hair)) }
        case .long:
            if attire.hair == 2 {
                // One plait, tied at the end.
                let pts = [head(-6.6, 2), head(-8.6, 6.6), head(-9.6, 11.2), head(-9.8, 15.8)]
                k.form([.polygon(crown)], look.hair, edge: edge(look.hair))
                for p in pts { k.form([.ellipse(center: p, rx: 3.0, ry: 2.8, rotation: 0)], look.hair, edge: edge(look.hair)) }
                k.line([head(-12, 18.6), head(-7.8, 18.6)], 1.6, look.hair == .slip ? .red : .slip)
            } else if attire.hair == 3 {
                // Let down to the shoulder blades.
                k.form([.polygon(crown), cap(head(-6.2, 2), head(-9.4, 10), 3.6, 3.6), cap(head(-9.4, 10), head(-10.4, 19), 3.6, 1.4)], look.hair, edge: edge(look.hair))
                k.line([head(-7.4, 4), head(-10, 15)], 1, edge(look.hair))
            } else {
                k.form([.polygon(crown), cap(head(-6.2, 2), head(-8.4, 11.5), 3.4, 2.4)], look.hair, edge: edge(look.hair))
            }
        case .knot:
            // Hair drawn back to a knot at the nape, its end hanging loose.
            switch attire.hair {
            case 2:
                // Coiled high, with a pin through it.
                k.form([.polygon(crown), .ellipse(center: head(-7.6, -6.4), rx: 4.6, ry: 4.2, rotation: 0)], look.hair, edge: edge(look.hair))
                k.line([head(-12.4, -10.6), head(-3.6, -3.4)], 1.1, look.hair == .slip ? .red : .slip)
            case 3:
                // A long plait down the back.
                k.form([.polygon(crown)], look.hair, edge: edge(look.hair))
                let end = waist + fwd * -(sh + 4) + up * -2
                for i in 0..<7 {
                    let t = Double(i) / 6, c = head(-8.4, 1.4).lerp(end, t) + fwd * (-3.4 * sin(t * .pi))
                    k.form([.ellipse(center: c, rx: 3.1 - t, ry: 3.1 - t * 0.6, rotation: 0)], look.hair, edge: edge(look.hair))
                }
                k.line([end + P(-2.4, 2.4), end + P(2.4, 2.4)], 1.6, look.hair == .slip ? .red : .slip)
            default:
                k.form([.polygon(crown), .ellipse(center: head(-9.2, 0.6), rx: 3.2, ry: 3.0, rotation: 0),
                        cap(head(-10, 2.5), shoulder + fwd * -(sh + 4.5) + up * -9, 2.2, 1.1)], look.hair, edge: edge(look.hair))
            }
        case .toFeet:
            // Sif's hair: all the way down, and gold.
            let foot = P(min(b.frontAnkle.x, b.backAnkle.x) - 11, -3)
            let mid = hip + fwd * -12.5 + up * 4
            k.form([.polygon(crown), cap(head(-6.4, 1), shoulder + fwd * -(sh + 2.5) + up * -2, 4.6, 5.4),
                    cap(shoulder + fwd * -(sh + 2.5) + up * -2, mid, 5.4, 5.0), cap(mid, foot, 5.0, 2.2)], .slip, edge: .glaze)
            let fall = [head(-6, -2), shoulder + fwd * -(sh + 2.5) + up * -4, mid + P(0.5, 0), foot + P(1, -4)]
            func along(_ t: Double) -> Point {
                let u = min(2.999, max(0, t) * 3), i = Int(u)
                return fall[i].lerp(fall[i + 1], u - Double(i))
            }
            switch attire.hair {
            case 1:
                // Bound with ribbon, all the way down.
                for i in 1...6 { let c = along(Double(i) / 6.6); k.line([c + P(-5, 0.6), c + P(5, -0.6)], 1.8, .red) }
            case 2:
                // One great plait.
                for i in 0...10 {
                    let c = along(0.06 + Double(i) * 0.085), r = 4.6 - Double(i) * 0.16
                    k.line([c + P(-r, -2.2), c + P(0, 1.8), c + P(r, -2.2)], 1.2, .glaze)
                }
                let c = along(0.97)
                k.line([c + P(-3, 0), c + P(3, 0)], 2, .red)
            case 3:
                // Loose, in waves.
                for dx in [-2.4, 1.2] {
                    let wave: [Point] = (0...22).map { i in
                        let sway: Double = 1.5 * sin(Double(i) * 1.1)
                        return along(Double(i) / 23) + P(dx + sway, 0)
                    }
                    k.line(wave, 1, dx < 0 ? .glaze : .red)
                }
            default:
                k.line(fall, 1, .red)
            }
        case .covered:
            // A linen kerchief, tied under the chin.
            k.form([.polygon([head(5.2, -6.4), head(0, -8.8), head(-6.4, -7.4), head(-9.2, -1), head(-8.6, 6.6), head(-2, 8.2), head(2.4, 6.4), head(0.6, -3.6)])],
                   .clay, edge: .glaze)
            if attire.hair == 1 { for (a, z) in [((-6.6, -5.4), (1.4, -7.0)), ((-8.4, -1.0), (0.0, -2.8)), ((-8.4, 3.4), (-0.4, 2.2))] { k.line([head(a.0, a.1), head(z.0, z.1)], 1.2, .red) } }
            if attire.hair == 2 { for (x, y) in [(-5.6, -4.6), (-1.4, -6.0), (-6.6, 0.2), (-2.6, -1.4), (-6.2, 4.8), (-2.4, 4.0)] { k.dot(head(x, y), 1, .red) } }
            if attire.hair == 3 { k.line([head(4.2, -5.6), head(-0.2, -2.8), head(0.8, 5.6)], 1.8, .red) }
        }
        if look.hairStyle != .covered, look.hairStyle != .toFeet, look.hat == .none, attire.hair == 1 {
            // A woven band about the brow.
            k.line([head(4.8, -4.6), head(-8, -3.0)], 2, look.hair == .slip ? .red : .slip)
        }

        switch look.beard {
        case .none: break
        case .short:
            k.form([.polygon([head(1.0, 5.0), head(6.2, 3.4), head(7.4, 9.5), head(3, 8)])], look.beardWool, edge: edge(look.beardWool))
        case .full:
            if attire.beard == 2 {
                // Combed into two.
                k.form([.polygon([head(-1.5, 4.6), head(6.4, 3.0), head(10.4, 9), head(10, 16.5), head(6, 11), head(3.4, 16), head(0.2, 10)])], look.beardWool, edge: edge(look.beardWool))
            } else {
                k.form([.polygon([head(-1.5, 4.6), head(6.4, 3.0), head(9.2, 8.5), head(6.4, 14.5), head(0.6, 10)])], look.beardWool, edge: edge(look.beardWool))
            }
            if attire.beard == 3 { k.form([.ellipse(center: head(6.2, 15.6), rx: 2, ry: 2.2, rotation: 0)], look.beardWool == .slip ? .red : .slip, edge: .glaze) }
        case .long:
            if attire.beard == 2 {
                // Plaited, with a ring at the end.
                k.form([.polygon([head(-1.6, 4.8), head(6.6, 3.0), head(9.4, 9), head(6.6, 12.5), head(1.6, 12)])], look.beardWool, edge: edge(look.beardWool))
                for i in 0..<3 { k.form([.ellipse(center: head(5.2 + Double(i) * 0.3, 14.5 + Double(i) * 4.2), rx: 3.0 - Double(i) * 0.3, ry: 2.6, rotation: 0)], look.beardWool, edge: edge(look.beardWool)) }
                k.line([head(3, 26), head(8.6, 26)], 1.8, look.beardWool == .slip ? .red : .slip)
            } else {
                k.form([.polygon([head(-1.6, 4.8), head(6.6, 3.0), head(10.2, 11), head(6.4, 25), head(0.4, 14)])], look.beardWool, edge: edge(look.beardWool))
            }
            if attire.beard == 3 { k.line([head(0.8, 14.6), head(9.4, 14.6)], 1.8, look.beardWool == .slip ? .red : .slip) }
        case .moustache:
            k.line([head(5.2, 3.4), head(9.6, 4.6), head(11.4, 2.6), head(10.2, 1.2)], 1.3, look.beardWool)
        }

        switch look.hat {
        case .none: break
        case .brim:
            // The broad hat Odin wears on his wanderings, low over the eye he lacks.
            k.form([.polygon([head(-6.0, -5.4), head(5.6, -5.0), head(3.4, -11.5), head(-3.6, -13.4), head(-6.6, -10)]),
                    .line([head(-10.5, -2.2), head(-5, -5.4), head(4, -5.4), head(10.5, -1.6)], width: 2.8)], look.hatWool)
            k.line([head(-5, -6.8), head(4.8, -6.4)], 1.2, .slip)
        case .cap:
            k.form([.polygon([head(-6.6, -4.4), head(5.6, -5.4), head(2, -11.5), head(-5, -15.5), head(-9.5, -12.5), head(-5.6, -11)])],
                   look.hatWool, edge: edge(look.hatWool))
            if attire.hat == 1 { k.line([head(-6, -5.8), head(5, -6.8)], 2, look.hatWool == .slip ? .red : .slip) }
            if attire.hat == 2 { k.form([.ellipse(center: head(-9.6, -13), rx: 2.4, ry: 2.4, rotation: 0)], look.hatWool == .slip ? .red : .slip, edge: .glaze) }
        case .hood:
            k.form([.polygon([head(5.6, -6.2), head(0, -9.6), head(-6.8, -9.4), head(-12.5, -5), head(-9.4, 1), head(-9.6, 8.6), head(-2.4, 8.2), head(-2.8, 0), head(0.6, -4.4)])],
                   look.hatWool, edge: edge(look.hatWool))
        case .circlet:
            // A band of gold across the brow, for a king.
            k.form([.polygon([head(6.2, -3.6), head(5.6, -7.4), head(-7.6, -5.4), head(-8.2, -1.6)])], look.hatWool, edge: .glaze)
            for x in [-5.0, -0.5, 4.0] { k.form([.ellipse(center: head(x, -8.4 - x * 0.12), rx: 1.6, ry: 1.9, rotation: 0)], look.hatWool, edge: .glaze) }
        case .helm:
            // A round helm with a guard for the nose. No horns.
            k.pale([.polygon([head(6.2, -2.8), head(5.4, -7.8), head(0.6, -12), head(-5.4, -10.4), head(-8.4, -4.6), head(-8.2, -0.8)])])
            k.form([.polygon([head(6, -3.2), head(8.4, -3.0), head(8.8, 1.2), head(6.8, 1.0)])], .slip, edge: .glaze)
            k.line([head(-7.6, -2.6), head(5.6, -4.4)], 1.2, .red)
        case .flame:
            k.form([.polygon([head(5, -5.5), head(6.5, -13), head(2, -9.6), head(1, -20), head(-3, -11), head(-8, -18), head(-8, -8), head(-14, -9),
                              head(-9, -1), head(-11.5, 4.5), head(-5, 5), head(-4, -2)])], .red)
            k.form([.polygon([head(2.5, -6.5), head(0.4, -13), head(-3, -7.5), head(-6.5, -11), head(-6.4, -3), head(-2.6, -4)])], .slip, edge: .red)
        case .veil:
            // Linen over the hair, falling to the small of the back.
            k.form([.polygon([head(5.4, -6.6), head(0, -10), head(-6.6, -8.6), head(-10, -2), shoulder + fwd * -(sh + 4) + up * -2, waist + fwd * -(sh + 3) + up * -2,
                              waist + fwd * -2 + up * 2, shoulder + fwd * -2 + up * 2, head(-2.2, 4), head(-0.4, -3.8)])], look.hatWool, edge: edge(look.hatWool))
            k.line([head(-5, -5.6), head(4.6, -5)], 1.4, look.hatWool == .slip ? .red : .slip)
        }

        var out = k.done()
        out.anchors["head"] = b.headCentre
        out.anchors["hand"] = b.frontHand
        out.anchors["backHand"] = b.backHand

        var front = Wool()
        if let holds { hold(holds, at: b.frontHand, into: &front) }
        out.append(front.d)

        var a = Wool()
        let (s, e, wr, h) = (b.frontShoulder, b.frontElbow, b.frontWrist, b.frontHand)
        a.form([cap(s, e, 3.7 * limb, 3.1 * limb), cap(e, wr, 3.1 * limb, 2.3 * limb)], look.tunic, edge: edge(look.tunic))
        a.line([e.lerp(wr, 0.78) + P(-2.4, 0.6), e.lerp(wr, 0.78) + P(2.4, -0.6)], 1.3, look.trim == look.tunic ? .clay : look.trim)
        if look.oneHand {
            // The wrist bound up in clean linen.
            a.pale([cap(e.lerp(wr, 0.72), wr, 3.0 * limb, 2.8 * limb)], .clay)
            a.line([e.lerp(wr, 0.86) + P(-2, 1.6), e.lerp(wr, 0.86) + P(2, -1.6)], 1, .glaze)
        } else {
            a.form([.ellipse(center: h, rx: 2.5 * limb, ry: 2.5 * limb, rotation: 0)], .glaze)
        }
        out.append(a.d)
        return out
    }

    private static func hold(_ c: Carried, at g: Point, into k: inout Wool) {
        switch c {
        case .hammer:
            // The shape of the hammer pendants: a heavy square head, a little
            // peaked, on a haft that came out short.
            k.form([cap(g.x, g.y + 7, g.x, g.y - 11, 1.6, 1.6)], .glaze)
            k.form([poly([(g.x - 10, g.y - 11), (g.x - 10, g.y - 19), (g.x, g.y - 22.5), (g.x + 10, g.y - 19), (g.x + 10, g.y - 11)])], .glaze)
            k.line([(g.x - 8, g.y - 13.5), (g.x + 8, g.y - 13.5)], 1.2, .slip)
            k.dot(g.x, g.y - 17.5, 1.3, .red)
        case .spear:
            let top = max(g.y - 58, -112)
            k.form([cap(g.x - 1, min(g.y + 22, -1), g.x + 1, top + 9, 1.0, 1.0)], .glaze)
            k.form([poly([(g.x + 1, top - 3), (g.x + 4.4, top + 6), (g.x + 1, top + 11), (g.x - 2.4, top + 6)])], .glaze)
            k.line([(g.x - 1.2, top + 13), (g.x + 3.2, top + 13)], 1.4, .slip)
        case .ring:
            // Draupnir: an arm-ring of gold.
            k.pale([ell(g.x + 1, g.y - 6, 6, 6)])
            k.flat(ell(g.x + 1, g.y - 6, 3.1, 3.1), .glaze)
            k.flat(ell(g.x + 1, g.y - 6, 2.1, 2.1), .clay)
        case .hair:
            // A hank of spun gold.
            k.pale([.line([P(g.x, g.y - 2), P(g.x + 3, g.y + 8), P(g.x - 1, g.y + 18), P(g.x + 2, g.y + 28)], width: 3.6),
                    cap(g.x + 2, g.y + 28, g.x + 4, g.y + 34, 1.8, 0.8)])
            k.line([P(g.x + 0.5, g.y + 2), P(g.x + 2.6, g.y + 9), P(g.x - 0.6, g.y + 18), P(g.x + 1.6, g.y + 26)], 1, .red)
        case .box:
            // Idun's box of ash wood, with the apples showing.
            for (dx, dy) in [(-3.5, -6.5), (2.0, -7.5), (6.5, -6.0)] { k.form([ell(g.x + dx, g.y + dy, 2.7, 2.7)], .red) }
            k.pale([poly([(g.x - 7.5, g.y - 5), (g.x + 10.5, g.y - 5), (g.x + 9.5, g.y + 5), (g.x - 6.5, g.y + 5)])], .clay)
            k.line([(g.x - 6.6, g.y - 1.6), (g.x + 9.8, g.y - 1.6)], 1, .glaze)
            k.dot(g.x + 1.6, g.y + 1.6, 1.1, .slip)
        case .apple:
            k.form([ell(g.x + 1.5, g.y - 3.5, 3.2, 3.2)], .red)
            k.line([(g.x + 1.5, g.y - 6.5), (g.x + 3, g.y - 9)], 1, .glaze)
        case .staff:
            k.form([cap(g.x + 1.5, -1, g.x - 1.5, g.y - 26, 1.2, 1.0)], .glaze)
        case .horn:
            // A drinking horn held out, as a guest is welcomed on the stones:
            // dark horn, with a mount of gold at the mouth and the tip.
            let pts = arcPts(g.x + 3, g.y - 12, 10, 12, from: 200, to: 80, steps: 8)
            let n = Double(pts.count - 1)
            for i in 0..<(pts.count - 1) { k.flat(cap(pts[i], pts[i + 1], 1.8 + 3.2 * Double(i) / n, 1.8 + 3.2 * Double(i + 1) / n), .clay) }
            for i in 0..<(pts.count - 1) { k.flat(cap(pts[i], pts[i + 1], 0.8 + 3.2 * Double(i) / n, 0.8 + 3.2 * Double(i + 1) / n), .glaze) }
            k.line([pts[pts.count - 1] + P(0.6, -4.4), pts[pts.count - 1] + P(0.6, 4.4)], 2, .slip)
            k.dot(pts[0], 1.5, .slip)
        case .scythe:
            // Haft in the hand, the long blade out in front at the top.
            let top = g.y - 34
            k.form([cap(g.x - 3, min(g.y + 34, -1), g.x + 2, top, 1.2, 1.2)], .red)
            k.form([poly([(g.x + 1, top - 2.5), (g.x + 14, top - 4), (g.x + 27, top + 3), (g.x + 33, top + 12), (g.x + 24, top + 5.5), (g.x + 13, top + 1.5), (g.x + 1, top + 2)])], .glaze)
        case .whetstone:
            k.pale([poly([(g.x - 2, g.y - 2.5), (g.x + 15, g.y - 6), (g.x + 16, g.y - 1.6), (g.x - 1, g.y + 2)])])
        case .auger:
            // A cross handle and a twisted bit.
            k.form([cap(g.x, g.y, g.x + 26, g.y, 1.2, 1.0)], .glaze)
            for i in 0..<4 { k.line([(g.x + 10 + Double(i) * 4.5, g.y - 3), (g.x + 13 + Double(i) * 4.5, g.y + 3)], 1.4, .red) }
            k.form([cap(g.x + 1, g.y - 9, g.x + 1, g.y + 9, 1.7, 1.7)], .red)
        case .ribbon:
            // Gleipnir: a thin silk ribbon, hanging in a loose wave.
            let pts = (0...16).map { i -> Point in
                let n = Double(i)
                let sway: Double = 3.2 * sin(n * 0.75)
                return P(g.x + sway + n * 0.4, g.y - 1 + n * 2.5)
            }
            k.pale([.line(pts, width: 2.6)])
        case .chain:
            // An iron fetter, link by link.
            for i in 0..<7 {
                let y = g.y + 2 + Double(i) * 6.4, wide = i % 2 == 0
                if y > -4 { break }
                k.form([ell(g.x + 1, y, wide ? 4.2 : 2.0, 4.4)], .glaze)
                if wide { k.flat(ell(g.x + 1, y, 1.7, 2.1), .clay) }
            }
        case .bow:
            let bend = arcPts(g.x - 10, g.y, 12, 30, from: 22, to: 158, steps: 12)
            k.line([bend[0], bend[12]], 1, .glaze)
            k.form([.line(bend, width: 2.2)], .red)
        case .bag:
            // A bag of provisions, its neck tied with a great many knots.
            k.pale([poly([(g.x - 3, g.y + 3), (g.x + 5, g.y + 3), (g.x + 15, g.y + 14), (g.x + 14, g.y + 27), (g.x - 10, g.y + 27), (g.x - 12, g.y + 14)])])
            k.form([poly([(g.x - 4, g.y + 2), (g.x - 5, g.y - 5), (g.x + 1, g.y - 2), (g.x + 7, g.y - 5), (g.x + 6, g.y + 2)])], .slip, edge: .glaze)
            k.line([(g.x - 4, g.y + 3), (g.x + 6, g.y + 3)], 1.8, .red)
            k.line([(g.x - 8, g.y + 16), (g.x + 11, g.y + 16)], 1, .red)
        case .lyre:
            // The flat lyre of the north: a long box of one piece, six strings, resting on the knee.
            let box = [P(g.x - 6, g.y + 13), P(g.x + 7, g.y + 13), P(g.x + 9, g.y + 2), P(g.x + 6, g.y - 20), P(g.x - 5, g.y - 20), P(g.x - 8, g.y + 2)]
            k.pale([.polygon(box)])
            k.flat(poly([(g.x - 3.4, g.y - 4), (g.x + 4.4, g.y - 4), (g.x + 3.8, g.y - 16.6), (g.x - 2.8, g.y - 16.6)]), .clay)
            for i in 0..<3 { let x = g.x - 1.7 + Double(i) * 2.2; k.line([(x, g.y - 17.5), (x, g.y + 8)], 1, .glaze) }
            k.line([(g.x - 4, g.y + 9.4), (g.x + 5, g.y + 9.4)], 1.6, .red)
        case .distaff:
            // Wool on the distaff, and the spindle hanging by its thread.
            k.form([cap(g.x - 3, g.y + 12, g.x + 3, g.y - 25, 1.1, 1.0)], .glaze)
            k.pale([ell(g.x + 1.8, g.y - 18, 5.4, 9, 8)], .clay)
            for dy in [-21.0, -15.0] { k.line([(g.x - 2.6, g.y + dy), (g.x + 6, g.y + dy - 1.4)], 1.4, .red) }
            let end = min(g.y + 34, -9)
            k.line([(g.x + 7, g.y - 14), (g.x + 11, g.y), (g.x + 11, end - 7)], 1, .slip)
            k.form([cap(g.x + 11, end - 8, g.x + 11, end + 4, 1, 0.8)], .glaze)
            k.pale([ell(g.x + 11, end - 2.6, 3.4, 3.2)])
            k.form([ell(g.x + 11, end + 2, 3.8, 1.5)], .red)
        case .rod:
            let tip = P(g.x + 42, g.y - 30)
            k.form([cap(P(g.x - 9, g.y + 7), tip, 1.3, 0.8)], .red)
            k.line([tip, P(tip.x + 1.5, -8)], 1, .glaze)
            k.form([ell(tip.x + 1.5, -8, 2, 2.6)], .slip, edge: .glaze)
        case .fish:
            // Held up by the gill.
            k.form([ell(g.x + 1, g.y + 13, 4.6, 11), poly([(g.x + 1, g.y + 21), (g.x - 5, g.y + 30), (g.x + 7, g.y + 30)])], .slip, edge: .glaze)
            k.dot(g.x + 2.4, g.y + 6, 1, .glaze)
            for dy in [10.0, 14, 18] { k.line([(g.x - 2, g.y + dy), (g.x + 1, g.y + dy + 2), (g.x + 4, g.y + dy)], 1, .red) }
        case .basket:
            k.form([.line(arcPts(g.x + 1, g.y + 8, 8, 9, from: -90, to: 90, steps: 10), width: 1.8)], .glaze)
            k.form([ell(g.x - 4, g.y + 8, 3.4, 3.2), ell(g.x + 2, g.y + 6.4, 3.6, 3.4), ell(g.x + 7, g.y + 8, 3.2, 3)], .red)
            k.pale([poly([(g.x - 10, g.y + 8), (g.x + 12, g.y + 8), (g.x + 9, g.y + 20), (g.x - 7, g.y + 20)])])
            for dy in [11.6, 15.4] { k.line([(g.x - 8, g.y + dy), (g.x + 10, g.y + dy)], 1, .glaze) }
            for dx in [-4.0, 1, 6] { k.line([(g.x + dx, g.y + 9), (g.x + dx * 0.9, g.y + 19)], 1, .glaze) }
        case .bucket:
            k.form([.line(arcPts(g.x + 1, g.y + 10, 7, 10, from: -90, to: 90, steps: 10), width: 1.4)], .glaze)
            k.pale([ell(g.x + 1, g.y + 10, 8, 2.4)], .clay)
            k.form([poly([(g.x - 7, g.y + 10.6), (g.x + 9, g.y + 10.6), (g.x + 7.4, g.y + 24), (g.x - 5.4, g.y + 24)])], .red)
            for dy in [14.0, 20.6] { k.line([(g.x - 6, g.y + dy), (g.x + 8, g.y + dy)], 1.5, .slip) }
        case .crook:
            let top = g.y - 30
            k.form([cap(g.x - 1.5, -1, g.x + 1.5, top, 1.2, 1.1),
                    .line(arcPts(g.x + 6, top, 4.6, 6, from: -90, to: 130, steps: 10), width: 2.2)], .red)
        case .tongs:
            // A glowing bar, held in the tongs.
            k.form([.line([P(g.x - 6, g.y + 5), P(g.x + 5, g.y - 2), P(g.x + 16, g.y - 7)], width: 1.6), .line([P(g.x - 7, g.y), P(g.x + 5, g.y - 3), P(g.x + 16, g.y - 4)], width: 1.6)], .glaze)
            k.form([cap(g.x + 15, g.y - 5.6, g.x + 26, g.y - 9, 1.9, 1.9)], .red)
            k.line([(g.x + 18, g.y - 6.6), (g.x + 25, g.y - 8.8)], 1, .slip)
        case .longHorn:
            // The horn at Utgard: so long that nobody sees the end of it.
            var pts = [P(g.x + 4, g.y - 13)]
            for i in 1...22 {
                let t = Double(i) / 22, fall = max(0, -g.y - 14)
                let dip: Double = 22 * sin(t * .pi * 0.62)
                pts.append(P(g.x + 4 + 46 * t, g.y - 13 + dip + fall * t * t))
            }
            func r(_ i: Int) -> Double { 5.4 - 4.0 * Double(i) / 22 }
            for i in 0..<22 { k.flat(cap(pts[i], pts[i + 1], r(i) + 1, r(i + 1) + 1), .clay) }
            for i in 0..<22 { k.flat(cap(pts[i], pts[i + 1], r(i), r(i + 1)), .glaze) }
            for i in [6, 12, 18] { k.line([pts[i] + P(1.5, -r(i)), pts[i] + P(-1.5, r(i))], 1.6, .slip) }
            k.form([.line([pts[0] + P(-1.5, -5.5), pts[0] + P(-0.5, 5.5)], width: 2)], .slip, edge: .glaze)
        }
    }
}
