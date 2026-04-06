import Foundation
import Testing
import PokeLennyContent
import PokeLennyDomain
import PokeLennyPersistence
@testable import PokeLennyUI

@MainActor
@Test func appStoreBootstrapsFromAutosaveIntoHomePhase() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let sessionStore = FileSessionStore(rootDirectory: tempRoot)
    let snapshot = SessionSnapshot.newGame(playerName: "Player")
    try sessionStore.save(snapshot, to: .autosave)

    let store = AppStore(contractBundle: makeBundle(), sessionStore: sessionStore)
    try store.bootstrap()

    #expect(store.phase == .home)
    #expect(store.activeSession == snapshot)
}

@MainActor
@Test func continueGameSeedsAutosaveBackedSessionWhenNeeded() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let store = AppStore(
        contractBundle: makeBundle(),
        sessionStore: FileSessionStore(rootDirectory: tempRoot)
    )
    try store.bootstrap()
    store.continueGame()

    #expect(store.phase == .overworld)
    #expect(store.activeSession?.overworld.playerTile == TilePosition(x: 6, y: 4))
}

@MainActor
@Test func presentEncounterAndDismissReturnsToOverworld() throws {
    let store = AppStore(contractBundle: makeBundle())
    try store.bootstrap()
    store.continueGame()
    store.presentEncounter(guestID: "guest-elena-verna")

    #expect(store.phase == .encounter)
    #expect(store.activeSession?.overworld.activeEncounter?.guestID == "guest-elena-verna")

    store.dismissEncounter()

    #expect(store.phase == .overworld)
    #expect(store.activeSession?.overworld.activeEncounter == nil)
}

@MainActor
@Test func appStoreBootstrapsToHomeWithLoadedContract() throws {
    let store = AppStore.preview(contractBundle: makeBundle())
    #expect(store.phase == .home)
    #expect(store.collectionGuestCount == 1)
}

@MainActor
@Test func appStoreBootstrapLoadsFlattenedBundleResources() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let savesRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: tempRoot, withIntermediateDirectories: true)
    try writeFlattenedContract(to: tempRoot)

    let store = AppStoreBootstrap.make(resourceRootURL: tempRoot, savesDirectory: savesRoot)

    #expect(store.phase == .home)
    #expect(store.collectionGuestCount == 1)
}

private func makeBundle() -> NativeContractBundle {
    NativeContractBundle(
        guestsEn: [
            GuestPayload(id: "guest-elena-verna", displayName: "Elena Verna", stage: 1)
        ],
        guestsZh: [],
        stages: [
            StagePayload(stage: 1, guestIDs: ["guest-elena-verna"])
        ],
        worlds: [
            WorldPayload(
                worldIndex: 0,
                key: "large-map",
                tilesetName: "tiles",
                tilesKey: "tiles",
                segmentWidth: 40,
                spawnableTileIDs: [],
                music: "overworld",
                layers: WorldLayerPayload(
                    below: nil,
                    world: "World",
                    above: nil,
                    objects: "Objects"
                )
            )
        ]
    )
}

private func writeFlattenedContract(to root: URL) throws {
    try Data(
        #"""
        [
            {"id":"guest-elena-verna","displayName":"Elena Verna","stage":1}
        ]
        """#.utf8
    ).write(to: root.appendingPathComponent("guests.en.json"))
    try Data("[]".utf8).write(to: root.appendingPathComponent("guests.zh.json"))
    try Data(
        #"""
        [
            {"stage":1,"guestIDs":["guest-elena-verna"]}
        ]
        """#.utf8
    ).write(to: root.appendingPathComponent("stages.json"))
    try Data(
        #"""
        [
            {
                "worldIndex":0,
                "key":"large-map",
                "tilesetName":"tiles",
                "tilesKey":"tiles",
                "segmentWidth":40,
                "spawnableTileIDs":[],
                "music":"overworld",
                "layers":{"below":null,"world":"World","above":null,"objects":"Objects"}
            }
        ]
        """#.utf8
    ).write(to: root.appendingPathComponent("worlds.json"))
}
