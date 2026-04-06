public enum FacingDirection: String, Codable, Equatable, Sendable {
    case up
    case down
    case left
    case right
}

public struct TilePosition: Codable, Equatable, Hashable, Sendable {
    public var x: Int
    public var y: Int

    public init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }
}

public struct ActiveEncounter: Codable, Equatable, Sendable {
    public var guestID: String

    public init(guestID: String) {
        self.guestID = guestID
    }
}

public struct OverworldState: Codable, Equatable, Sendable {
    public var worldIndex: Int
    public var segmentIndex: Int
    public var playerTile: TilePosition
    public var facing: FacingDirection
    public var unlockedStage: Int
    public var activeEncounter: ActiveEncounter?

    public init(
        worldIndex: Int,
        segmentIndex: Int,
        playerTile: TilePosition,
        facing: FacingDirection,
        unlockedStage: Int,
        activeEncounter: ActiveEncounter? = nil
    ) {
        self.worldIndex = worldIndex
        self.segmentIndex = segmentIndex
        self.playerTile = playerTile
        self.facing = facing
        self.unlockedStage = unlockedStage
        self.activeEncounter = activeEncounter
    }

    public static func stageOneStart() -> OverworldState {
        OverworldState(
            worldIndex: 0,
            segmentIndex: 0,
            playerTile: TilePosition(x: 6, y: 4),
            facing: .down,
            unlockedStage: 1
        )
    }
}
