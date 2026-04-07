import Foundation
import Testing
import PokeLennyAI
import PokeLennyContent
import PokeLennyDomain
import PokeLennyPersistence
@testable import PokeLennyUI

@MainActor
@Test func appStoreBootstrapsFromAutosaveIntoHomePhase() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let sessionStore = FileSessionStore(rootDirectory: tempRoot)
    let settingsURL = tempRoot.appendingPathComponent("settings.json")
    let snapshot = SessionSnapshot.newGame(playerName: "Player")
    try sessionStore.save(snapshot, to: .autosave)

    let store = AppStore(
        contractBundle: makeBundle(),
        sessionStore: sessionStore,
        settingsStore: UserSettingsStore(fileURL: settingsURL)
    )
    try store.bootstrap()

    #expect(store.phase == .home)
    #expect(store.activeSession == snapshot)
}

@MainActor
@Test func continueGameSeedsAutosaveBackedSessionWhenNeeded() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let store = AppStore(
        contractBundle: makeBundle(),
        sessionStore: FileSessionStore(rootDirectory: tempRoot),
        settingsStore: UserSettingsStore(fileURL: tempRoot.appendingPathComponent("settings.json"))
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
    let settingsURL = tempRoot.appendingPathComponent("settings.json")
    var snapshot = SessionSnapshot.newGame(playerName: "Player")
    snapshot.battle = BattleState.preview(guestID: "guest-elena-verna")
    try sessionStore.save(snapshot, to: .autosave)

    let store = AppStore(
        contractBundle: makeBundle(),
        sessionStore: sessionStore,
        settingsStore: UserSettingsStore(fileURL: settingsURL)
    )
    try store.bootstrap()
    store.continueGame()

    #expect(store.phase == .battle)
}

@MainActor
@Test func continueGameRestoresBattleResultFromAutosave() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let sessionStore = FileSessionStore(rootDirectory: tempRoot)
    let settingsURL = tempRoot.appendingPathComponent("settings.json")
    var snapshot = SessionSnapshot.newGame(playerName: "Player")
    var battle = BattleState.preview(guestID: "guest-elena-verna")
    battle.phase = .result
    battle.won = true
    snapshot.battle = battle
    try sessionStore.save(snapshot, to: .autosave)

    let store = AppStore(
        contractBundle: makeBundle(),
        sessionStore: sessionStore,
        settingsStore: UserSettingsStore(fileURL: settingsURL)
    )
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
    let settingsURL = URL(fileURLWithPath: NSTemporaryDirectory())
        .appendingPathComponent(UUID().uuidString)
        .appendingPathExtension("json")
    try FileManager.default.createDirectory(at: tempRoot, withIntermediateDirectories: true)
    try writeFlattenedContract(to: tempRoot)

    let store = AppStoreBootstrap.make(
        resourceRootURL: tempRoot,
        savesDirectory: savesRoot,
        settingsFileURL: settingsURL
    )

    #expect(store.phase == .home)
    #expect(store.collectionGuestCount == 1)
}

@MainActor
@Test func appStoreBootstrapsWithPersistedSettings() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let settingsURL = tempRoot.appendingPathComponent("settings.json")
    let settingsStore = UserSettingsStore(fileURL: settingsURL)
    try settingsStore.save(
        UserSettings(
            preferences: AppPreferences(
                language: .simplifiedChinese,
                prefersReducedMotion: true,
                aiHintsEnabled: false
            ),
            preferredAIProviderIdentifier: "gemini"
        )
    )

    let store = AppStore(
        contractBundle: makeBundle(),
        sessionStore: FileSessionStore(rootDirectory: tempRoot),
        settingsStore: settingsStore
    )
    try store.bootstrap()

    #expect(store.userSettings.preferences.language == .simplifiedChinese)
    #expect(store.userSettings.preferredAIProviderIdentifier == "gemini")
}

@MainActor
@Test func saveGameCreatesManualSlotSummaryAndLoadGameRestoresEncounterPhase() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let settingsURL = tempRoot.appendingPathComponent("settings.json")
    let settingsStore = UserSettingsStore(fileURL: settingsURL)
    let store = AppStore(
        contractBundle: makeBundle(),
        sessionStore: FileSessionStore(rootDirectory: tempRoot),
        settingsStore: settingsStore
    )
    try store.bootstrap()
    store.updatePreferences(
        AppPreferences(
            language: .simplifiedChinese,
            prefersReducedMotion: false,
            aiHintsEnabled: true
        )
    )
    store.continueGame()
    store.presentEncounter(guestID: "guest-elena-verna")
    store.saveGame(to: .slot1)

    #expect(store.manualSaveSlots.count == 1)
    #expect(store.manualSaveSlots.first?.slot == .slot1)

    let reloaded = AppStore(
        contractBundle: makeBundle(),
        sessionStore: FileSessionStore(rootDirectory: tempRoot),
        settingsStore: settingsStore
    )
    try reloaded.bootstrap()
    reloaded.loadGame(from: .slot1)

    #expect(reloaded.phase == .encounter)
    #expect(reloaded.currentEncounterProfile?.locale == "zh")
}

@MainActor
@Test func startNewGameReplacesExistingSession() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let store = AppStore(
        contractBundle: makeBundle(),
        sessionStore: FileSessionStore(rootDirectory: tempRoot),
        settingsStore: UserSettingsStore(fileURL: tempRoot.appendingPathComponent("settings.json"))
    )
    try store.bootstrap()
    store.continueGame()
    store.presentEncounter(guestID: "guest-elena-verna")

    store.startNewGame(playerName: "Fresh")

    #expect(store.activeSession?.playerName == "Fresh")
    #expect(store.phase == .overworld)
    #expect(store.activeSession?.overworld.activeEncounter == nil)
}

@MainActor
@Test func openSaveSlotsTransitionsIntoDedicatedPhase() throws {
    let store = AppStore(contractBundle: makeBundle())
    try store.bootstrap()

    store.openSaveSlots()

    #expect(store.phase == .saveSlots)
}

@MainActor
@Test func startBattleUsesPreferredLanguageContent() throws {
    let store = AppStore(contractBundle: makeBundle())
    try store.bootstrap()
    store.updatePreferences(
        AppPreferences(
            language: .simplifiedChinese,
            prefersReducedMotion: false,
            aiHintsEnabled: true
        )
    )
    store.continueGame()
    store.presentEncounter(guestID: "guest-elena-verna")

    store.startBattle()

    #expect(store.activeBattle?.guest.title == "增长顾问")
    #expect(store.activeBattle?.questions.first?.prompt == "问题 1")
}

@MainActor
@Test func collectionEntriesUseLocalizedFallbackPerGuest() throws {
    let store = AppStore(contractBundle: makePartiallyLocalizedBundle())
    try store.bootstrap()
    store.updatePreferences(
        AppPreferences(
            language: .simplifiedChinese,
            prefersReducedMotion: false,
            aiHintsEnabled: true
        )
    )

    #expect(store.collectionEntries.count == 2)
    #expect(store.collectionEntries.first?.title == "增长顾问")
    #expect(store.collectionEntries.last?.displayName == "English Only")
    #expect(store.collectionEntries.last?.title == "Solo Founder")
}

@MainActor
@Test func appStorePersistsAIProviderConfigurationThroughStoreLayer() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let settingsURL = tempRoot.appendingPathComponent("settings.json")
    let configurationStore = AIProviderConfigurationStore(
        fileURL: tempRoot.appendingPathComponent("ai-provider-configurations.json"),
        credentialStore: InMemoryCredentialStore()
    )
    let store = AppStore(
        contractBundle: makeBundle(),
        sessionStore: FileSessionStore(rootDirectory: tempRoot),
        settingsStore: UserSettingsStore(fileURL: settingsURL),
        aiConfigurationStore: configurationStore
    )
    try store.bootstrap()

    try store.saveAIProviderConfiguration(
        provider: .gemini,
        baseURLString: "https://example.com/v1beta",
        modelIdentifier: "gemini-custom",
        apiKey: "secret-key"
    )

    let reloaded = AppStore(
        contractBundle: makeBundle(),
        sessionStore: FileSessionStore(rootDirectory: tempRoot),
        settingsStore: UserSettingsStore(fileURL: settingsURL),
        aiConfigurationStore: configurationStore
    )
    try reloaded.bootstrap()

    #expect(reloaded.preferredAIProvider == .gemini)
    #expect(try reloaded.aiConfiguration(for: .gemini).profile.baseURL == URL(string: "https://example.com/v1beta")!)
    #expect(try reloaded.aiConfiguration(for: .gemini).profile.modelIdentifier == "gemini-custom")
    #expect(try reloaded.apiKey(for: .gemini) == "secret-key")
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
        guestsZh: [
            GuestPayload(
                id: "guest-elena-verna",
                displayName: "Elena Verna",
                title: "增长顾问",
                avatarPath: "assets/elena-front.webp",
                stage: 1,
                episodeURL: "https://example.com/elena-verna",
                episodeTitle: "Elena Verna",
                locale: "zh",
                questions: [
                    GuestQuestionPayload(
                        id: "guest-elena-verna-q1",
                        prompt: "问题 1",
                        choices: ["A", "B", "C", "D"],
                        answer: "A",
                        explanation: "解释 1",
                        difficulty: "easy"
                    ),
                    GuestQuestionPayload(
                        id: "guest-elena-verna-q2",
                        prompt: "问题 2",
                        choices: ["A", "B", "C", "D"],
                        answer: "A",
                        explanation: "解释 2",
                        difficulty: "easy"
                    ),
                    GuestQuestionPayload(
                        id: "guest-elena-verna-q3",
                        prompt: "问题 3",
                        choices: ["A", "B", "C", "D"],
                        answer: "A",
                        explanation: "解释 3",
                        difficulty: "medium"
                    ),
                    GuestQuestionPayload(
                        id: "guest-elena-verna-q4",
                        prompt: "问题 4",
                        choices: ["A", "B", "C", "D"],
                        answer: "A",
                        explanation: "解释 4",
                        difficulty: "medium"
                    ),
                    GuestQuestionPayload(
                        id: "guest-elena-verna-q5",
                        prompt: "问题 5",
                        choices: ["A", "B", "C", "D"],
                        answer: "A",
                        explanation: "解释 5",
                        difficulty: "hard"
                    )
                ]
            )
        ],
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

private func makePartiallyLocalizedBundle() -> NativeContractBundle {
    NativeContractBundle(
        guestsEn: [
            GuestPayload(
                id: "guest-elena-verna",
                displayName: "Elena Verna",
                title: "Growth Advisor",
                avatarPath: nil,
                stage: 1,
                episodeURL: nil,
                episodeTitle: nil,
                locale: "en",
                questions: []
            ),
            GuestPayload(
                id: "guest-english-only",
                displayName: "English Only",
                title: "Solo Founder",
                avatarPath: nil,
                stage: 2,
                episodeURL: nil,
                episodeTitle: nil,
                locale: "en",
                questions: []
            )
        ],
        guestsZh: [
            GuestPayload(
                id: "guest-elena-verna",
                displayName: "Elena Verna",
                title: "增长顾问",
                avatarPath: nil,
                stage: 1,
                episodeURL: nil,
                episodeTitle: nil,
                locale: "zh",
                questions: []
            )
        ],
        stages: [
            StagePayload(stage: 1, guestIDs: ["guest-elena-verna"]),
            StagePayload(stage: 2, guestIDs: ["guest-english-only"])
        ],
        worlds: []
    )
}

private final class InMemoryCredentialStore: CredentialStore, @unchecked Sendable {
    private var keys: [AIProvider: String] = [:]

    func loadAPIKey(for provider: AIProvider) throws -> String? {
        keys[provider]
    }

    func saveAPIKey(_ apiKey: String, for provider: AIProvider) throws {
        keys[provider] = apiKey
    }

    func deleteAPIKey(for provider: AIProvider) throws {
        keys[provider] = nil
    }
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
