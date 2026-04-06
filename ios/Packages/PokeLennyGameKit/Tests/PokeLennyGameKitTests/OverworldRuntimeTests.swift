import Testing
import PokeLennyDomain
@testable import PokeLennyGameKit

@Test func runtimeBlocksMovementIntoCollisionTiles() {
    let map = OverworldMapDefinition.stageOnePrototype(
        encounterGuest: OverworldNPCDescriptor(
            id: "guest-elena-verna",
            displayName: "Elena Verna",
            tile: TilePosition(x: 10, y: 4)
        )
    )
    var runtime = OverworldRuntime(map: map, state: .stageOneStart())

    let event = runtime.move(.up)

    #expect(event == .blocked)
    #expect(runtime.state.playerTile == TilePosition(x: 6, y: 4))
}

@Test func runtimeRaisesEncounterWhenPlayerMovesWithinRange() {
    let map = OverworldMapDefinition.stageOnePrototype(
        encounterGuest: OverworldNPCDescriptor(
            id: "guest-elena-verna",
            displayName: "Elena Verna",
            tile: TilePosition(x: 10, y: 4)
        )
    )
    var runtime = OverworldRuntime(
        map: map,
        state: OverworldState(
            worldIndex: 0,
            segmentIndex: 0,
            playerTile: TilePosition(x: 7, y: 4),
            facing: .right,
            unlockedStage: 1
        )
    )

    let first = runtime.move(.right)
    let second = runtime.move(.right)
    let movedState = OverworldState(
        worldIndex: 0,
        segmentIndex: 0,
        playerTile: TilePosition(x: 8, y: 4),
        facing: .right,
        unlockedStage: 1
    )

    #expect(first == .moved(movedState))
    #expect(second == .encounter(guestID: "guest-elena-verna", state: runtime.state))
    #expect(runtime.state.playerTile == TilePosition(x: 9, y: 4))
}
