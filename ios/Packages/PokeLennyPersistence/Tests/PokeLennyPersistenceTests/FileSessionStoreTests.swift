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
