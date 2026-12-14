import Foundation

/// One thing in a scene, as a story script names it.
public struct ActorSpec: Equatable, Codable, Sendable {
    public let name: String
    public let pose: String?
    public let holds: String?

    public init(name: String, pose: String? = nil, holds: String? = nil) {
        self.name = name
        self.pose = pose
        self.holds = holds
    }
}

/// One register of the cloth and the words spoken while it is woven.
public struct SceneSpec: Equatable, Codable, Sendable {
    /// Left to right. Empty means a register of ornament.
    public let actors: [ActorSpec]
    public let firstWord: Int
    public let wordCount: Int

    public init(actors: [ActorSpec], firstWord: Int, wordCount: Int) {
        self.actors = actors
        self.firstWord = firstWord
        self.wordCount = wordCount
    }
}
