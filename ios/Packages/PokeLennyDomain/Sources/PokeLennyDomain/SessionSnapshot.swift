public struct SessionSnapshot: Codable, Equatable, Sendable {
    public var playerName: String
    public var currentStage: Int
    public var player: PlayerState
    public var collection: CollectionState
    public var overworld: OverworldState
    public var battle: BattleState?

    public init(
        playerName: String,
        currentStage: Int,
        player: PlayerState,
        collection: CollectionState,
        overworld: OverworldState,
        battle: BattleState? = nil
    ) {
        self.playerName = playerName
        self.currentStage = currentStage
        self.player = player
        self.collection = collection
        self.overworld = overworld
        self.battle = battle
    }

    public static func newGame(playerName: String) -> SessionSnapshot {
        SessionSnapshot(
            playerName: playerName,
            currentStage: 1,
            player: PlayerState(level: 1, xp: 0, hp: 100, maxHP: 100),
            collection: CollectionState(),
            overworld: .stageOneStart(),
            battle: nil
        )
    }
}
