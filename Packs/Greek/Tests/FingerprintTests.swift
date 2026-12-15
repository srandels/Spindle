import Dispatch
import LoomKit
import XCTest
@testable import GreekPack

/// A short name for exactly what was woven: one thread or region different
/// and the fingerprint is different. FNV-1a, 64 bits, as 16 hex digits.
enum Fingerprint {
    static func of(_ weaver: Weaver) -> String {
        var hash = FNV1a()
        hash.add(weaver.cloth.encoded())
        for scene in weaver.scenes { hash.add(scene.regions) }
        return hash.hex
    }

    static func of(_ scene: ComposedScene) -> String {
        var hash = FNV1a()
        for panel in [scene.overhang, scene.panel] {
            for y in 0..<panel.height { for x in 0..<panel.width { hash.add(panel[x, y].rawValue) } }
        }
        hash.add(scene.regions)
        hash.add("\(scene.threadOut)".utf8)
        return hash.hex
    }

    private struct FNV1a {
        private var value: UInt64 = 0xcbf2_9ce4_8422_2325

        mutating func add(_ byte: UInt8) { value = (value ^ UInt64(byte)) &* 0x0000_0100_0000_01b3 }

        mutating func add<Bytes: Sequence>(_ bytes: Bytes) where Bytes.Element == UInt8 {
            for byte in bytes { add(byte) }
        }

        mutating func add(_ regions: [Region]) {
            for r in regions { add("\(r.name),\(r.x),\(r.y),\(r.width),\(r.height);".utf8) }
        }

        var hex: String {
            let digits = String(value, radix: 16)
            return String(repeating: "0", count: 16 - digits.count) + digits
        }
    }
}

/// The same story, seed and layout must always give the same cloth. If this
/// fails and the look was not meant to change, the change that broke it is
/// wrong. If it was meant to, record again and say so in the pull request.
/// Hidden details are left out, so adding one never changes a fingerprint.
/// Something new, such as a story just added, has no recorded fingerprint: it
/// is printed, not refused, and can be recorded in the same way:
///
///     SPINDLE_RECORD_FINGERPRINTS=1 swift test --package-path Packs --filter FingerprintTests 2>&1 | grep '^        "'
final class FingerprintTests: XCTestCase {
    static let seeds: [UInt64] = [1, 42, 2026]

    func testWeavingHasNotDrifted() throws {
        let pack = try Greek.pack()
        let stories = try pack.storyIDs().map { ($0, try pack.story(id: $0)) }
        var jobs: [(key: String, fingerprint: () -> String)] = []
        for layout in [Layout.hanging, .frieze] {
            for seed in Self.seeds {
                for (id, story) in stories {
                    jobs.append(("story/\(id)/\(layout.rawValue)/\(seed)", {
                        Fingerprint.of(Weaver.weave(story: story, seed: seed, pack: pack, layout: layout, details: []))
                    }))
                }
                jobs.append(("loom/\(layout.rawValue)/\(seed)", {
                    var loom = Weaver(seed: seed, pack: pack, layout: layout, story: nil, details: [])
                    for _ in 0..<1_200 { loom.tick() }
                    return Fingerprint.of(loom)
                }))
            }
        }
        for entry in pack.cast.entries {
            // Unposed as well: a chariot with no pose stands empty.
            for pose in [nil] + entry.poses.map(Optional.some) {
                jobs.append(("cast/\(entry.name)/\(pose ?? "-")", {
                    let scene = SceneSpec(actors: [ActorSpec(name: entry.name, pose: pose)], firstWord: 0, wordCount: 1)
                    return Fingerprint.of(Composer.compose(
                        scene, mood: .calm, ornaments: pack.style.ornaments, cast: pack.cast, flow: .down, threadIn: 40, seed: 5, mistake: false))
                }))
            }
        }

        // Each weaving stands alone, so they run side by side: one at a time
        // this takes minutes in a debug build.
        var woven = [String](repeating: "", count: jobs.count)
        woven.withUnsafeMutableBufferPointer { slots in
            let slots = slots
            DispatchQueue.concurrentPerform(iterations: jobs.count) { slots[$0] = jobs[$0].fingerprint() }
        }
        let now = Dictionary(uniqueKeysWithValues: zip(jobs.map(\.key), woven))

        if ProcessInfo.processInfo.environment["SPINDLE_RECORD_FINGERPRINTS"] != nil {
            // Written in one go: printed, the lines get mixed up with the failure below.
            let table = now.keys.sorted().map { "        \"\($0)\": \"\(now[$0]!)\",\n" }.joined()
            FileHandle.standardOutput.write(Data(table.utf8))
        }
        // Everything recorded must be woven still, and exactly so; only what differs is named.
        let expected = Self.recorded.merging(Self.wovenOtherwiseHere) { _, here in here }
        let drifted = expected.keys.filter { now[$0] != expected[$0] }.sorted()
        let found = drifted.map { "\($0): \(now[$0] ?? "not woven")" }.joined(separator: "\n")
        XCTAssertEqual(drifted, [], "\(drifted.count) of \(now.count) fingerprints differ from the recorded ones. Woven now:\n\(found)")

        let new = now.keys.filter { expected[$0] == nil }.sorted()
        if !new.isEmpty {
            let table = new.map { "        \"\($0)\": \"\(now[$0]!)\",\n" }.joined()
            FileHandle.standardOutput.write(Data("\(new.count) fingerprints are not recorded yet. That is no failure:\n\(table)".utf8))
        }
    }

    /// Since a missing record is allowed, taking one away must not pass unseen.
    func testNoFingerprintWasTakenAway() {
        XCTAssertGreaterThanOrEqual(Self.recorded.count, 469)
    }

    /// The table below was recorded on a Mac. Linux weaves these two a little
    /// differently, the same way every time, most likely because its `sin` and `cos` round
    /// differently in the last place. Only the tests run there, never the app.
    #if os(Linux)
    static let wovenOtherwiseHere = [
        "story/baucis/frieze/42": "48ba14a23e392811",
        "story/baucis/hanging/42": "a7d678fa6e0dfc53",
    ]
    #else
    static let wovenOtherwiseHere: [String: String] = [:]
    #endif

    /// "story/<id>/<layout>/<seed>", "loom/<layout>/<seed>", "cast/<name>/<pose or ->"
    static let recorded: [String: String] = [
        "cast/aegeus/-": "483ddcc8f144ec7b",
        "cast/aegeus/carry": "288006e48751311d",
        "cast/aegeus/fall": "76b15c25133fb25a",
        "cast/aegeus/grapple": "3a830682bc1deef2",
        "cast/aegeus/kneel": "3716bfaa6e2acc2e",
        "cast/aegeus/reach": "e89710ce215d3221",
        "cast/aegeus/sit": "b8e4b146851556d3",
        "cast/aegeus/stand": "483ddcc8f144ec7b",
        "cast/aegeus/stride": "02d725246972330c",
        "cast/aethra/-": "99e26e3650624bc1",
        "cast/aethra/carry": "7bac5b8306560a98",
        "cast/aethra/fall": "49bfb21a7ae45829",
        "cast/aethra/grapple": "324a7ab19f68714d",
        "cast/aethra/kneel": "72b4bd0d63a2c815",
        "cast/aethra/reach": "ef2d6c0a56db4319",
        "cast/aethra/sit": "2816879866a73fb1",
        "cast/aethra/stand": "99e26e3650624bc1",
        "cast/aethra/stride": "62d251b2ab07b77d",
        "cast/altar/-": "8c75480b69f89af8",
        "cast/amphora/-": "5e3ce605d1e6e0b5",
        "cast/aphrodite/-": "92f7c1518da2b09f",
        "cast/aphrodite/carry": "dfec6b24f01441a4",
        "cast/aphrodite/fall": "ec26ee0376552ef3",
        "cast/aphrodite/grapple": "95deb8f05199bc25",
        "cast/aphrodite/kneel": "f951ddf2fe3353fa",
        "cast/aphrodite/reach": "0390248da851f50a",
        "cast/aphrodite/sit": "3b841180653293b6",
        "cast/aphrodite/stand": "92f7c1518da2b09f",
        "cast/aphrodite/stride": "2770c19f218600f4",
        "cast/arachne/-": "a28f519277f259e2",
        "cast/arachne/carry": "74ead5184c02cd2c",
        "cast/arachne/fall": "7706cdbd5c3c8aa9",
        "cast/arachne/grapple": "a883a156827c0e8e",
        "cast/arachne/kneel": "dab384cf9c4f6888",
        "cast/arachne/reach": "6cd28a58c7c64a7a",
        "cast/arachne/sit": "65c2541c6dd34e38",
        "cast/arachne/stand": "a28f519277f259e2",
        "cast/arachne/stride": "ac4d4fc26eaafb65",
        "cast/ariadne/-": "1ac112fdc8319174",
        "cast/ariadne/carry": "3afd9b64108ef7b8",
        "cast/ariadne/fall": "c78a14a6b672dbf7",
        "cast/ariadne/grapple": "a6d711ac6772699f",
        "cast/ariadne/kneel": "7f4a5e7a00c53a8b",
        "cast/ariadne/reach": "0c7df5913f021b1a",
        "cast/ariadne/sit": "0e2396a491c97a25",
        "cast/ariadne/stand": "1ac112fdc8319174",
        "cast/ariadne/stride": "723eccac063a9a10",
        "cast/arion/-": "eae24fab79ef539d",
        "cast/arion/carry": "2bea394ed4cae7c5",
        "cast/arion/fall": "2597c1a6550d6a02",
        "cast/arion/grapple": "30f68d2c1ce8f21a",
        "cast/arion/kneel": "be162e89e09101ba",
        "cast/arion/reach": "b4618e3df5b69320",
        "cast/arion/sit": "d730e916301ec985",
        "cast/arion/stand": "eae24fab79ef539d",
        "cast/arion/stride": "16ad947066fabe53",
        "cast/athena/-": "f44665836eb28f76",
        "cast/athena/carry": "ab5568263a8f4496",
        "cast/athena/fall": "b74256c3af933d86",
        "cast/athena/grapple": "396b88ce62f11538",
        "cast/athena/kneel": "22824b10c5f5ee23",
        "cast/athena/reach": "c79361afaf605b47",
        "cast/athena/sit": "f19344392a64edb0",
        "cast/athena/stand": "f44665836eb28f76",
        "cast/athena/stride": "6091c6491e8c2c3e",
        "cast/baucis/-": "192a3f3518d9c11b",
        "cast/baucis/carry": "a208f7a97b22bf12",
        "cast/baucis/fall": "98f45b8aeb66050f",
        "cast/baucis/grapple": "7ad8c61821921ac5",
        "cast/baucis/kneel": "c043595d95f3fd6f",
        "cast/baucis/reach": "ebafe9bf100ef98c",
        "cast/baucis/sit": "6a088b816413c941",
        "cast/baucis/stand": "192a3f3518d9c11b",
        "cast/baucis/stride": "17280b4b0496f837",
        "cast/bird/-": "9d34735987637b37",
        "cast/bull/-": "f03fc1496a7b7935",
        "cast/cave/-": "95eb960824fd6e36",
        "cast/cerberus/-": "51c66f10604f5cd5",
        "cast/chariot/-": "095db11cb6125cbc",
        "cast/chariot/driven": "f4d438a55bb31763",
        "cast/charon/-": "229ebcecc330ceeb",
        "cast/charon/carry": "c0c0cf376d98fd3c",
        "cast/charon/fall": "58abfc3d1ccd309b",
        "cast/charon/grapple": "674a3005793c1805",
        "cast/charon/kneel": "62099df23965d00b",
        "cast/charon/reach": "ec350bf2d7563a6c",
        "cast/charon/sit": "feef3b0b76e6ae9a",
        "cast/charon/stand": "229ebcecc330ceeb",
        "cast/charon/stride": "5a0b944092b9f520",
        "cast/clouds/-": "8cd160eb5be2e0b9",
        "cast/column/-": "4e3ec19f64b99c52",
        "cast/crone/-": "10c776a5f7f14f91",
        "cast/crone/carry": "f8be8e26bb027d2c",
        "cast/crone/fall": "562f48223e132473",
        "cast/crone/grapple": "e466f40664ba2b61",
        "cast/crone/kneel": "4341f98b9883c79b",
        "cast/crone/reach": "878346d42cdf3060",
        "cast/crone/sit": "0350707a46c59b55",
        "cast/crone/stand": "10c776a5f7f14f91",
        "cast/crone/stride": "9b23c0167c2efed9",
        "cast/deer/-": "cbc96674c3e760e3",
        "cast/demeter/-": "854c000ba14ad3bc",
        "cast/demeter/carry": "d9723df5911f966f",
        "cast/demeter/fall": "f06c3ffe0c078ef0",
        "cast/demeter/grapple": "4dad8627f75f9c38",
        "cast/demeter/kneel": "ee430a3eb17955b4",
        "cast/demeter/reach": "525c87a6ef81010c",
        "cast/demeter/sit": "e888fafe914fe080",
        "cast/demeter/stand": "854c000ba14ad3bc",
        "cast/demeter/stride": "16b3b752b6c0dfce",
        "cast/dionysus/-": "40fda3ef0f707bb0",
        "cast/dionysus/carry": "1d7057f6a200d674",
        "cast/dionysus/fall": "450f1d0d20d66508",
        "cast/dionysus/grapple": "09e3113243f09487",
        "cast/dionysus/kneel": "72cb4cf7f5d0b627",
        "cast/dionysus/reach": "89fb36fbaddc1690",
        "cast/dionysus/sit": "97a125d6b6b3799b",
        "cast/dionysus/stand": "40fda3ef0f707bb0",
        "cast/dionysus/stride": "bfecbb53bbd63514",
        "cast/dolphin/-": "701e4c9528a7ee1c",
        "cast/echo/-": "deab9e3b07759c69",
        "cast/echo/carry": "78b32c1b0457e835",
        "cast/echo/fall": "7c697529aa20c87c",
        "cast/echo/grapple": "0f4e60e2b7023c78",
        "cast/echo/kneel": "d3a804cf91174e54",
        "cast/echo/reach": "3d3745ac3352bac3",
        "cast/echo/sit": "e2874f7fcc2dc80e",
        "cast/echo/stand": "deab9e3b07759c69",
        "cast/echo/stride": "a6ce3aa0e4ea4193",
        "cast/elder/-": "f1aef00f0e3b2a0e",
        "cast/elder/carry": "1dd79b9148a30d45",
        "cast/elder/fall": "b6a4781794d03454",
        "cast/elder/grapple": "e00242092f7872ea",
        "cast/elder/kneel": "39d16465cfeccd4c",
        "cast/elder/reach": "9e2e18eba842e38b",
        "cast/elder/sit": "6ab8f0ef1fd096db",
        "cast/elder/stand": "f1aef00f0e3b2a0e",
        "cast/elder/stride": "37cc56823d2fea95",
        "cast/eros/-": "302e4ce8318cbc26",
        "cast/eros/carry": "91aaf6d3b7db869f",
        "cast/eros/fall": "58ecdf233ed93d5c",
        "cast/eros/grapple": "d4c3520bbd977a67",
        "cast/eros/kneel": "3a22cdc7afea7375",
        "cast/eros/reach": "b7f777e70b890468",
        "cast/eros/sit": "2dbeb7cd72385bf3",
        "cast/eros/stand": "302e4ce8318cbc26",
        "cast/eros/stride": "9764a4bc2af9415d",
        "cast/eurydice/-": "1325e2be84ae99b4",
        "cast/eurydice/carry": "c4c10eae2ee6b988",
        "cast/eurydice/fall": "d26735dd8e900855",
        "cast/eurydice/grapple": "0ca1f1123f069dad",
        "cast/eurydice/kneel": "7818facf3cc0e649",
        "cast/eurydice/reach": "afe01b05c047c20e",
        "cast/eurydice/sit": "b882ea0c94c28ca3",
        "cast/eurydice/stand": "1325e2be84ae99b4",
        "cast/eurydice/stride": "28ff40825fc012da",
        "cast/fish/-": "2d58991d35e8bddc",
        "cast/flowers/-": "95bfae62f963a9d7",
        "cast/gate/-": "6b659af53e52969d",
        "cast/god/-": "de6a97ae56172981",
        "cast/god/carry": "6b52998eab8cd1b6",
        "cast/god/fall": "c69b222a0c734409",
        "cast/god/grapple": "861fd655f80b03d6",
        "cast/god/kneel": "ef07e2e72e11043f",
        "cast/god/reach": "eaf088b6484e7e16",
        "cast/god/sit": "ce290e3a484d8ca5",
        "cast/god/stand": "de6a97ae56172981",
        "cast/god/stride": "3d54d21e2e9980e2",
        "cast/goddess/-": "52cee005c5cb3736",
        "cast/goddess/carry": "6783a3d2ae0c8b15",
        "cast/goddess/fall": "337d0cd8dc92ebd4",
        "cast/goddess/grapple": "347f9421d45da292",
        "cast/goddess/kneel": "653a95bb6739075d",
        "cast/goddess/reach": "1dd54193ed8d9dd3",
        "cast/goddess/sit": "b47bde00788346a1",
        "cast/goddess/stand": "52cee005c5cb3736",
        "cast/goddess/stride": "08e2071f6edad263",
        "cast/goose/-": "517d85be37d5130a",
        "cast/hades/-": "d3071cc7ac6f2d0c",
        "cast/hades/carry": "4125c2b175758a21",
        "cast/hades/fall": "9b23af19b3d8017a",
        "cast/hades/grapple": "3c57ede6ed34a9dd",
        "cast/hades/kneel": "efe10b40a8396af0",
        "cast/hades/reach": "eab45af5385b7555",
        "cast/hades/sit": "993c7211b45c8a4a",
        "cast/hades/stand": "d3071cc7ac6f2d0c",
        "cast/hades/stride": "774582064f10f47d",
        "cast/hera/-": "ca2005638e6b025c",
        "cast/hera/carry": "fb82e8ab7fd898ad",
        "cast/hera/fall": "6310ace9fa3ad01c",
        "cast/hera/grapple": "bf8ef51f98a44348",
        "cast/hera/kneel": "bc5952af568ce490",
        "cast/hera/reach": "ab555e09890e272c",
        "cast/hera/sit": "5e3ab7302ff2537c",
        "cast/hera/stand": "ca2005638e6b025c",
        "cast/hera/stride": "c205199f9e2698a4",
        "cast/hermes/-": "1ac0256459179bca",
        "cast/hermes/carry": "a9a314ec1f224709",
        "cast/hermes/fall": "0937cca6fabe6cb4",
        "cast/hermes/grapple": "6f3a220824000ffd",
        "cast/hermes/kneel": "1da26b0790915a97",
        "cast/hermes/reach": "0dfc86bd5b5bab71",
        "cast/hermes/sit": "4c3a99496a0d4c45",
        "cast/hermes/stand": "1ac0256459179bca",
        "cast/hermes/stride": "81ec424d5f8e2bec",
        "cast/hero/-": "0a0e893d990e1038",
        "cast/hero/carry": "e5b7b428d1e39447",
        "cast/hero/fall": "41be9c8e46087eae",
        "cast/hero/grapple": "6077d91cef8e9fd9",
        "cast/hero/kneel": "158d691a320f9047",
        "cast/hero/reach": "dec3d8b3ec18284b",
        "cast/hero/sit": "ea3dd93749e8b58f",
        "cast/hero/stand": "0a0e893d990e1038",
        "cast/hero/stride": "d4697ce5272ca291",
        "cast/horse/-": "18c3373bf7700d32",
        "cast/hut/-": "c268fbf0cc871e5f",
        "cast/jason/-": "cf27da09b237ade1",
        "cast/jason/carry": "6cae0d52a1d82806",
        "cast/jason/fall": "7952dff5ba1a9e03",
        "cast/jason/grapple": "34a90ae3c3ba0a06",
        "cast/jason/kneel": "1376921f44cd54ba",
        "cast/jason/reach": "8b9db38390b6791e",
        "cast/jason/sit": "ef3a8e3669931ce8",
        "cast/jason/stand": "cf27da09b237ade1",
        "cast/jason/stride": "5a6a91950ff7d7ba",
        "cast/king/-": "ed457b7ab6ec67cc",
        "cast/king/carry": "76d9110601172d82",
        "cast/king/fall": "50503b5b5fa7e113",
        "cast/king/grapple": "e033aacba86f40d7",
        "cast/king/kneel": "549d89432ad03b13",
        "cast/king/reach": "082632e855f4f9b2",
        "cast/king/sit": "579eb889c4d18a4e",
        "cast/king/stand": "ed457b7ab6ec67cc",
        "cast/king/stride": "da1bc5b026f83eed",
        "cast/labyrinth/-": "81ea69f2412680d1",
        "cast/loom/-": "2f35f9a9db63bcca",
        "cast/maiden/-": "4a855010cd5ee9c0",
        "cast/maiden/carry": "22da976585d5a8bc",
        "cast/maiden/fall": "0497961b33ae14a1",
        "cast/maiden/grapple": "20c82fd4db199d19",
        "cast/maiden/kneel": "4023befac1bfef79",
        "cast/maiden/reach": "3870740732ee845e",
        "cast/maiden/sit": "0d5b030eccf5b2a7",
        "cast/maiden/stand": "4a855010cd5ee9c0",
        "cast/maiden/stride": "08727d530513108e",
        "cast/minos/-": "6e5ae387e1e99cb9",
        "cast/minos/carry": "8bb9bec9c03c8645",
        "cast/minos/fall": "cbff3872b01cec4c",
        "cast/minos/grapple": "2141d469e2950b9c",
        "cast/minos/kneel": "1b4d891f7a432f66",
        "cast/minos/reach": "257ec4ca0f9ae883",
        "cast/minos/sit": "3ea8fc1b2b453acb",
        "cast/minos/stand": "6e5ae387e1e99cb9",
        "cast/minos/stride": "e17a64febe7d2734",
        "cast/minotaur/-": "1eb429104e13923a",
        "cast/minotaur/carry": "049c0e4515b59e8a",
        "cast/minotaur/fall": "9ddafd7326a9eaa4",
        "cast/minotaur/grapple": "bb95c20fd95e9ffd",
        "cast/minotaur/kneel": "5772de8f526c234b",
        "cast/minotaur/reach": "69c36dabf04f2247",
        "cast/minotaur/sit": "e39fc47b38a61cfe",
        "cast/minotaur/stand": "1eb429104e13923a",
        "cast/minotaur/stride": "534cdf87fd53b6fa",
        "cast/moon/-": "07e95853718f5c8f",
        "cast/mountain/-": "ae8c7abb19725a95",
        "cast/narcissus-flower/-": "98a162600ece2ea8",
        "cast/narcissus/-": "2585681df4f1b86d",
        "cast/narcissus/carry": "f82802d69ec34079",
        "cast/narcissus/fall": "695e4d2b8c04ce66",
        "cast/narcissus/grapple": "2726813ed813fea2",
        "cast/narcissus/kneel": "fc68c2842e29cb3e",
        "cast/narcissus/reach": "ffae38b97bdf29ec",
        "cast/narcissus/sit": "50c753a462f22099",
        "cast/narcissus/stand": "2585681df4f1b86d",
        "cast/narcissus/stride": "e198798efb853f13",
        "cast/olive/-": "ce625cd10e0eafd8",
        "cast/orpheus/-": "3039407153421c56",
        "cast/orpheus/carry": "1f2c759861a2d6c6",
        "cast/orpheus/fall": "4b1d7cdd4c6eb1e1",
        "cast/orpheus/grapple": "76d51f7bdb663e39",
        "cast/orpheus/kneel": "e1dcb5aaa1976a71",
        "cast/orpheus/reach": "ec6b4210adc45bd3",
        "cast/orpheus/sit": "41d780ac6fc31fea",
        "cast/orpheus/stand": "3039407153421c56",
        "cast/orpheus/stride": "46cb6faaccbd43b4",
        "cast/owl/-": "1230f64dfc3d29bd",
        "cast/periander/-": "9885de61313ed26f",
        "cast/periander/carry": "a8d4bf6294b1ae43",
        "cast/periander/fall": "40644e722c903966",
        "cast/periander/grapple": "8e86659fa14ef3ee",
        "cast/periander/kneel": "c0f98565dc80409c",
        "cast/periander/reach": "236ced941c6faee5",
        "cast/periander/sit": "60f24668ac0ea295",
        "cast/periander/stand": "9885de61313ed26f",
        "cast/periander/stride": "0a48fa69791347d6",
        "cast/persephone/-": "c6db28f7c7a51941",
        "cast/persephone/carry": "116d811d6009c005",
        "cast/persephone/fall": "6544504532a2bec4",
        "cast/persephone/grapple": "9488f8c58d179960",
        "cast/persephone/kneel": "4d3cd33e9be79d14",
        "cast/persephone/reach": "39f87b2bc2453b83",
        "cast/persephone/sit": "8973170082ffb8ee",
        "cast/persephone/stand": "c6db28f7c7a51941",
        "cast/persephone/stride": "293d46ebd5affc4b",
        "cast/philemon/-": "b8d324ca4fe1cde8",
        "cast/philemon/carry": "ff7c69c32be3401b",
        "cast/philemon/fall": "aebc5d0858aec78c",
        "cast/philemon/grapple": "6b6909cb760e20ea",
        "cast/philemon/kneel": "150b9e1770b71834",
        "cast/philemon/reach": "c10867e077203423",
        "cast/philemon/sit": "0a36239d61f62671",
        "cast/philemon/stand": "b8d324ca4fe1cde8",
        "cast/philemon/stride": "8df40eb7371060ff",
        "cast/pittheus/-": "640ba62e3b33de82",
        "cast/pittheus/carry": "9b27669728816ac1",
        "cast/pittheus/fall": "08452f1411cf7f9a",
        "cast/pittheus/grapple": "8cc2fc51895a81a0",
        "cast/pittheus/kneel": "512fa02dcb19b9ea",
        "cast/pittheus/reach": "a62fd34240a46c35",
        "cast/pittheus/sit": "ae8d35c9e6761e77",
        "cast/pittheus/stand": "640ba62e3b33de82",
        "cast/pittheus/stride": "711f95d831b2b515",
        "cast/pomegranate-tree/-": "3245a1bff978a64e",
        "cast/pool/-": "b57344532b84628f",
        "cast/psyche/-": "55ff6aaf82ef3842",
        "cast/psyche/carry": "baa2297de2cbc202",
        "cast/psyche/fall": "aceb2a0dae1c9b6b",
        "cast/psyche/grapple": "2037b26d7abed323",
        "cast/psyche/kneel": "6d8331b683ff8a33",
        "cast/psyche/reach": "f2caa8e1bd3c13d0",
        "cast/psyche/sit": "915c1199c1a39e99",
        "cast/psyche/stand": "55ff6aaf82ef3842",
        "cast/psyche/stride": "abb1c7056b4c079c",
        "cast/queen/-": "07bf26045018593e",
        "cast/queen/carry": "9ccdc9640c363939",
        "cast/queen/fall": "fc374f6a91aa398a",
        "cast/queen/grapple": "a66601bfd40ff296",
        "cast/queen/kneel": "6bf49b071dc0960e",
        "cast/queen/reach": "592106521227aeb2",
        "cast/queen/sit": "e51dc11329adbcae",
        "cast/queen/stand": "07bf26045018593e",
        "cast/queen/stride": "21f506b089ed6a84",
        "cast/reeds/-": "1b762e1f2a7ee0b2",
        "cast/rock/-": "fff5d1cbb960e91f",
        "cast/sailor/-": "fc50a75a81a2d14b",
        "cast/sailor/carry": "f354de6356016347",
        "cast/sailor/fall": "c1401cd9291f924a",
        "cast/sailor/grapple": "f6649b64ce3f1a40",
        "cast/sailor/kneel": "3eef4ab2db2f196f",
        "cast/sailor/reach": "574ebc4d7f317d98",
        "cast/sailor/sit": "3430c88bc49a41db",
        "cast/sailor/stand": "fc50a75a81a2d14b",
        "cast/sailor/stride": "28168366f0acac13",
        "cast/ship/-": "b245dcf8df883d59",
        "cast/snake/-": "031dd9822b2dc6f0",
        "cast/spider/-": "15e5f1495e37df6c",
        "cast/stars/-": "ab3cc35aba805a4f",
        "cast/sun/-": "409b9eb0b4a25dee",
        "cast/table/-": "e4f6fb621b02e349",
        "cast/tapestry/-": "9da547e37c955c95",
        "cast/temple/-": "f47ccccb34ae7155",
        "cast/theseus/-": "002cde5f20c932ed",
        "cast/theseus/carry": "2bcd8f28ebf797ea",
        "cast/theseus/fall": "5ed8868772772eaf",
        "cast/theseus/grapple": "5accf43d6dbf593a",
        "cast/theseus/kneel": "e079d9182f310236",
        "cast/theseus/reach": "75c97fb8cf4ea59a",
        "cast/theseus/sit": "375634d59fc9cc2c",
        "cast/theseus/stand": "002cde5f20c932ed",
        "cast/theseus/stride": "ebf842ec96907146",
        "cast/throne/-": "b22733e059439e83",
        "cast/tree/-": "c2ebd0330a40c03d",
        "cast/tripod/-": "9b3448458b8f9779",
        "cast/twin-trees/-": "a727252033224ec9",
        "cast/waves/-": "9ec222b6baaa57cc",
        "cast/weaver/-": "10c3a9fbb7562de8",
        "cast/weaver/carry": "a21e8a4a153266da",
        "cast/weaver/fall": "6d4aa0a5bf0a7249",
        "cast/weaver/grapple": "cc5e72c1069a1f70",
        "cast/weaver/kneel": "0fb983a322c25c5e",
        "cast/weaver/reach": "d6a89272952c9d64",
        "cast/weaver/sit": "b4f853a94706d890",
        "cast/weaver/stand": "10c3a9fbb7562de8",
        "cast/weaver/stride": "0920101d47d6dc23",
        "cast/wheat-field/-": "d6f3a82c34077ce6",
        "cast/youth/-": "5f88a5d3e30c9439",
        "cast/youth/carry": "1941f9962119c295",
        "cast/youth/fall": "bdfca21028076f72",
        "cast/youth/grapple": "3a61569f403bda1a",
        "cast/youth/kneel": "cc678aaf31a9fa46",
        "cast/youth/reach": "ee2be33ddf1ccca4",
        "cast/youth/sit": "4d2ef8e89a6d9c29",
        "cast/youth/stand": "5f88a5d3e30c9439",
        "cast/youth/stride": "972df0e2e15a4e17",
        "cast/zeus/-": "5c9f5ebfda7080fe",
        "cast/zeus/carry": "6acb5503e1011cfd",
        "cast/zeus/fall": "43c2553e799bcd0c",
        "cast/zeus/grapple": "fbda61809d212f03",
        "cast/zeus/kneel": "e954ebc71732828e",
        "cast/zeus/reach": "aa215b8e63487b41",
        "cast/zeus/sit": "0b58e1fc58c625e4",
        "cast/zeus/stand": "5c9f5ebfda7080fe",
        "cast/zeus/stride": "b39ce1269b3741fb",
        "loom/frieze/1": "817e0209d3244bea",
        "loom/frieze/2026": "5902bf2fb39cbf43",
        "loom/frieze/42": "f32d9af0bf0f0175",
        "loom/hanging/1": "6d3c4613006ac138",
        "loom/hanging/2026": "9462ac705bfd02d5",
        "loom/hanging/42": "08c8fed59f563507",
        "story/arachne/frieze/1": "89b84731a6da3403",
        "story/arachne/frieze/2026": "bbd8f12f50de8628",
        "story/arachne/frieze/42": "fe7e24c454dc01a6",
        "story/arachne/hanging/1": "c3043063e91ff370",
        "story/arachne/hanging/2026": "d172f3e65fd85298",
        "story/arachne/hanging/42": "6ac04a3e5b67ebe9",
        "story/arion/frieze/1": "2c3e6226555ae8d0",
        "story/arion/frieze/2026": "5f80040ca9e30fdb",
        "story/arion/frieze/42": "e9b8b612504f5ae1",
        "story/arion/hanging/1": "6df73e796dadc814",
        "story/arion/hanging/2026": "2240d2f63a08cfc9",
        "story/arion/hanging/42": "e4baf085d990f504",
        "story/baucis/frieze/1": "69b035e2889847b3",
        "story/baucis/frieze/2026": "c8a1b7a3f20d90ed",
        "story/baucis/frieze/42": "55b497ccd7626623",
        "story/baucis/hanging/1": "c6ce408f99d180d1",
        "story/baucis/hanging/2026": "633845a067d31b30",
        "story/baucis/hanging/42": "8900d9866669e9fb",
        "story/echo/frieze/1": "8a12b150ba328ccf",
        "story/echo/frieze/2026": "facb5339478fff61",
        "story/echo/frieze/42": "8e55d773235277ba",
        "story/echo/hanging/1": "4d9d55b61dc41b72",
        "story/echo/hanging/2026": "caa1bee1e5137020",
        "story/echo/hanging/42": "11573e50b59e92bf",
        "story/orpheus-sirens/frieze/1": "2da9b5efdfd7c15c",
        "story/orpheus-sirens/frieze/2026": "1fce8f0beda99e86",
        "story/orpheus-sirens/frieze/42": "d0022836e43d161a",
        "story/orpheus-sirens/hanging/1": "1c5158530c3e639e",
        "story/orpheus-sirens/hanging/2026": "3f71ef8ff234c267",
        "story/orpheus-sirens/hanging/42": "176c01c1c9e93e69",
        "story/orpheus/frieze/1": "419e324a8876372a",
        "story/orpheus/frieze/2026": "3381e40bd3c9ae16",
        "story/orpheus/frieze/42": "43ad5ef505382fea",
        "story/orpheus/hanging/1": "17e630d9cc266781",
        "story/orpheus/hanging/2026": "465dfe216ffd1022",
        "story/orpheus/hanging/42": "1e2a04d90c3d13bb",
        "story/persephone/frieze/1": "368d476b6b19a847",
        "story/persephone/frieze/2026": "b5e8185f5b74837c",
        "story/persephone/frieze/42": "8e61336e79124b26",
        "story/persephone/hanging/1": "6d4450cf29c070b7",
        "story/persephone/hanging/2026": "45c716c3705e149b",
        "story/persephone/hanging/42": "f031f49762d44d14",
        "story/psyche/frieze/1": "8b8ccaf28c4b4e06",
        "story/psyche/frieze/2026": "1a7986968395ccf8",
        "story/psyche/frieze/42": "2b539dcf4884358a",
        "story/psyche/hanging/1": "f20b1ed1909619c3",
        "story/psyche/hanging/2026": "59d333f8b4375b4f",
        "story/psyche/hanging/42": "c6b1f70052a7220d",
        "story/theseus-stone/frieze/1": "14d3fdf77554950b",
        "story/theseus-stone/frieze/2026": "edf0cb6c42862794",
        "story/theseus-stone/frieze/42": "53fc03275b716226",
        "story/theseus-stone/hanging/1": "396d570a6faf8593",
        "story/theseus-stone/hanging/2026": "032b9c34ed255b36",
        "story/theseus-stone/hanging/42": "e3e27dd9d90e8478",
        "story/theseus/frieze/1": "2f9b3e4b1e8b08c6",
        "story/theseus/frieze/2026": "bf8f80bf6bb724c7",
        "story/theseus/frieze/42": "28ff03a852fcf9a5",
        "story/theseus/hanging/1": "9cb7da7817fbd025",
        "story/theseus/hanging/2026": "0489fce08e1d3828",
        "story/theseus/hanging/42": "1d0b0b786daf8f52",
    ]
}
