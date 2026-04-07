import Foundation
import Testing
import PokeLennyDomain
@testable import PokeLennyPersistence

@Test func fileSessionStoreRoundTripsSaveSlots() throws {
    let tempDir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let store = FileSessionStore(rootDirectory: tempDir)
    let snapshot = SessionSnapshot.newGame(playerName: "Player")

    try store.save(snapshot, to: .slot1)
    let loaded = try store.load(from: .slot1)

    #expect(loaded == snapshot)
}

@Test func fileSessionStoreBuildsSlotSummaryListsSlotsAndDeletesEntries() throws {
    let tempDir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let store = FileSessionStore(rootDirectory: tempDir)
    var snapshot = SessionSnapshot.newGame(playerName: "Lenny")
    snapshot.currentStage = 7
    snapshot.player.level = 5
    snapshot.player.hp = 72
    snapshot.collection.capture(guestID: "guest-elena-verna")
    snapshot.collection.capture(guestID: "guest-brian-balfour")

    try store.save(snapshot, to: .slot2)

    let summary = try #require(try store.summary(for: .slot2))
    let listedSlots = try store.listSlots()

    #expect(summary.slot == .slot2)
    #expect(summary.playerName == "Lenny")
    #expect(summary.currentStage == 7)
    #expect(summary.playerLevel == 5)
    #expect(summary.playerCurrentHP == 72)
    #expect(summary.capturedGuestCount == 2)
    #expect(listedSlots.map(\.slot).contains(.slot2))

    try store.delete(.slot2)

    #expect(try store.summary(for: .slot2) == nil)
    #expect(try store.listSlots().isEmpty)
}
