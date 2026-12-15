import Foundation
import LoomKit

/// The Norse myths, woven as a northern wall hanging inside a rune-stone serpent.
public enum Norse {
    public static func pack() throws -> Pack {
        guard let folder else { throw StoryError.missingResources }
        return Pack(
            id: "norse",
            name: "Norse myths",
            summary: "Myths of the north, woven in three dyes inside the coils of a serpent.",
            style: try Style.norseSerpent(),
            cast: NorseCast(),
            calmCast: NorseCast.calm,
            resources: folder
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
