import Testing
@testable import PokeLennyDomain

@Test func newGameSeedsStageOneOverworldState() {
    let snapshot = SessionSnapshot.newGame(playerName: "Player")

    #expect(snapshot.currentStage == 1)
    #expect(snapshot.overworld.worldIndex == 0)
    #expect(snapshot.overworld.segmentIndex == 0)
    #expect(snapshot.overworld.playerTile == TilePosition(x: 6, y: 4))
    #expect(snapshot.overworld.facing == .down)
    #expect(snapshot.overworld.unlockedStage == 1)
    #expect(snapshot.overworld.activeEncounter == nil)
}
