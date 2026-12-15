import GreekPack
import JapanesePack
import LoomKit
import NorsePack

/// The traditions in this build.
public enum Packs {
    /// The first is the default: it supplies the endless loom, and the colours
    /// for a cloth whose own tradition is not here.
    public static func all() throws -> [Pack] {
        [
            try Greek.pack(),
            try Japanese.pack(),
            try Norse.pack(),
        ]
    }

    public static func pack(id: String) throws -> Pack? {
        try all().first { $0.id == id }
    }

    /// The tradition a saved cloth was woven in.
    public static func pack(styleID: String) throws -> Pack? {
        try all().first { $0.style.id == styleID }
    }

    public static func defaultPack() throws -> Pack {
        try all()[0]
    }
}
