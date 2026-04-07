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
@Test func startBattleFromEncounterTransitionsIntoBattlePhase() throws {
    let store = AppStore(contractBundle: makeBundle())
    try store.bootstrap()
    store.continueGame()
    store.presentEncounter(guestID: "guest-elena-verna")

    store.startBattle()

    #expect(store.phase == .battle)
    #expect(store.activeSession?.battle?.guest.id == "guest-elena-verna")
    #expect(store.activeSession?.battle?.questions.count == 3)
}

@MainActor
@Test func winningBattleCapturesGuestAndRemovesNpcFromPrototypeMap() throws {
    let store = AppStore(contractBundle: makeBundle())
    try store.bootstrap()
    store.continueGame()
    store.presentEncounter(guestID: "guest-elena-verna")
    store.startBattle()

    store.submitBattleAnswer(0)
    store.advanceBattle()
    store.submitBattleAnswer(0)
    store.advanceBattle()
    store.submitBattleAnswer(0)
    store.advanceBattle()
    store.finishBattleResult()

    #expect(store.phase == .overworld)
    #expect(store.activeSession?.collection.capturedGuestIDs.contains("guest-elena-verna") == true)
    #expect(store.currentPrototypeMap?.encounterGuests.isEmpty == true)
}

@MainActor
@Test func continueGameRestoresActiveBattleFromAutosave() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let sessionStore = FileSessionStore(rootDirectory: tempRoot)
    var snapshot = SessionSnapshot.newGame(playerName: "Player")
    snapshot.battle = BattleState.preview(guestID: "guest-elena-verna")
    try sessionStore.save(snapshot, to: .autosave)

    let store = AppStore(contractBundle: makeBundle(), sessionStore: sessionStore)
    try store.bootstrap()
    store.continueGame()

    #expect(store.phase == .battle)
}

@MainActor
@Test func continueGameRestoresBattleResultFromAutosave() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let sessionStore = FileSessionStore(rootDirectory: tempRoot)
    var snapshot = SessionSnapshot.newGame(playerName: "Player")
    var battle = BattleState.preview(guestID: "guest-elena-verna")
    battle.phase = .result
    battle.won = true
    snapshot.battle = battle
    try sessionStore.save(snapshot, to: .autosave)

    let store = AppStore(contractBundle: makeBundle(), sessionStore: sessionStore)
    try store.bootstrap()
    store.continueGame()

    #expect(store.phase == .battleResult)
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
            GuestPayload(
                id: "guest-elena-verna",
                displayName: "Elena Verna",
                title: "Growth Advisor",
                avatarPath: "assets/elena-front.webp",
                stage: 1,
                episodeURL: "https://example.com/elena-verna",
                episodeTitle: "Elena Verna",
                locale: "en",
                questions: [
                    GuestQuestionPayload(
                        id: "guest-elena-verna-q1",
                        prompt: "Question 1",
                        choices: ["A", "B", "C", "D"],
                        answer: "A",
                        explanation: "Explanation 1",
                        difficulty: "easy"
                    ),
                    GuestQuestionPayload(
                        id: "guest-elena-verna-q2",
                        prompt: "Question 2",
                        choices: ["A", "B", "C", "D"],
                        answer: "A",
                        explanation: "Explanation 2",
                        difficulty: "easy"
                    ),
                    GuestQuestionPayload(
                        id: "guest-elena-verna-q3",
                        prompt: "Question 3",
                        choices: ["A", "B", "C", "D"],
                        answer: "A",
                        explanation: "Explanation 3",
                        difficulty: "medium"
                    ),
                    GuestQuestionPayload(
                        id: "guest-elena-verna-q4",
                        prompt: "Question 4",
                        choices: ["A", "B", "C", "D"],
                        answer: "A",
                        explanation: "Explanation 4",
                        difficulty: "medium"
                    ),
                    GuestQuestionPayload(
                        id: "guest-elena-verna-q5",
                        prompt: "Question 5",
                        choices: ["A", "B", "C", "D"],
                        answer: "A",
                        explanation: "Explanation 5",
                        difficulty: "hard"
                    )
                ]
            )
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
