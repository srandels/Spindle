import Foundation
import LoomKit

/// The Greek myths, woven as Attic black-figure.
public enum Greek {
    public static func pack() throws -> Pack {
        guard let folder else { throw StoryError.missingResources }
        return Pack(
            id: "greek",
            name: "Greek myths",
            summary: "Myths of ancient Greece, woven as black-figure pottery is painted.",
            style: try Style.greekBlackFigure(),
            cast: GreekCast(),
            calmCast: GreekCast.calm,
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
