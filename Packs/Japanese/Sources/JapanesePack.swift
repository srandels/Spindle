import Foundation
import LoomKit

/// Japanese folk tales, woven as irezumi, the full-body tattoo.
public enum Japanese {
    public static func pack() throws -> Pack {
        guard let folder else { throw StoryError.missingResources }
        return Pack(
            id: "japanese",
            name: "Japanese tales",
            summary: "Folk tales of Japan, woven as the old tattoo masters drew them.",
            style: try Style.japaneseIrezumi(),
            cast: JapaneseCast(),
            calmCast: JapaneseCast.calm,
            resources: folder,
            // Five notes, after the koto: spacious, with hardly any drone.
            tuning: Tuning(tonic: 146.83, ratios: [1, 9.0 / 8, 6.0 / 5, 3.0 / 2, 8.0 / 5], pace: 1.3, ring: 1.2, brightness: 0.6, drone: 0.15)
        )
    }

    /// Where this pack's `Stories`, `Motifs` and `Narration` are.
    static var folder: URL? {
        // The bundle's layout differs between Apple platforms and Linux, so
        // look in each place the copied folders can end up.
        let bundle = Bundle.module
        let roots = [bundle.resourceURL, bundle.bundleURL].compactMap { $0 }
        return roots.flatMap { [$0.appendingPathComponent("Resources", isDirectory: true), $0] }
            .first { FileManager.default.fileExists(atPath: $0.appendingPathComponent("Stories").path) }
    }
}
