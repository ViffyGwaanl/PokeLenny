import Foundation
import Testing
@testable import PokeLennyDomain

@Test func sessionSnapshotRoundTripsBattleStateAndCapture() throws {
    let snapshot = SessionSnapshot(
        playerName: "Player",
        currentStage: 1,
        player: PlayerState(level: 1, xp: 0, hp: 90, maxHP: 100),
        collection: CollectionState(capturedGuestIDs: ["guest-elena-verna"]),
        overworld: .stageOneStart(),
        battle: BattleState.preview(guestID: "guest-elena-verna")
    )

    let data = try JSONEncoder().encode(snapshot)
    let decoded = try JSONDecoder().decode(SessionSnapshot.self, from: data)

    #expect(decoded.battle?.guest.id == "guest-elena-verna")
    #expect(decoded.collection.capturedGuestIDs.contains("guest-elena-verna"))
}
