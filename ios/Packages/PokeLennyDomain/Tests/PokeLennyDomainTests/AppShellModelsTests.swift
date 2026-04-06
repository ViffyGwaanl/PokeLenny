import Testing
@testable import PokeLennyDomain

@Test func defaultSessionSnapshotStartsAtStageOne() {
    let snapshot = SessionSnapshot.newGame(playerName: "Player")

    #expect(snapshot.currentStage == 1)
    #expect(snapshot.player.level == 1)
    #expect(snapshot.player.hp == 100)
    #expect(snapshot.collection.capturedGuestIDs.isEmpty)
}
