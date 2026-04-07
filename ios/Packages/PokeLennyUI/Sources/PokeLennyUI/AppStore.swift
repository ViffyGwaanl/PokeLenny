import Foundation
import Observation
import PokeLennyAI
import PokeLennyContent
import PokeLennyDomain
import PokeLennyGameKit
import PokeLennyPersistence

@MainActor
@Observable
public final class AppStore {
    public struct CollectionEntry: Equatable, Sendable {
        public let id: String
        public let displayName: String
        public let title: String?
        public let stage: Int?
        public let questionCount: Int
        public let isCaptured: Bool
    }

    public enum Phase: Equatable {
        case launching
        case home
        case saveSlots
        case collection
        case settings
        case aiConfiguration
        case overworld
        case encounter
        case battle
        case battleResult
    }

    public private(set) var phase: Phase
    public private(set) var contractBundle: NativeContractBundle
    public private(set) var activeSession: SessionSnapshot?
    public private(set) var userSettings: UserSettings
    public private(set) var manualSaveSlots: [SaveSlotSummary]
    public private(set) var encounterCatalog: StageEncounterCatalog
    public private(set) var guestBattleCatalog: GuestBattleCatalog
    private let battleFixture: BattleFixtureBundle
    private let sessionStore: FileSessionStore?
    private let settingsStore: UserSettingsStore?
    private let aiConfigurationStore: AIProviderConfigurationStore?

    static let defaultBattleFixture = BattleFixtureBundle(
        rules: BattleRulesPayload(
            bossGuestNames: ["Brian Balfour"],
            defaultQuestionCount: 3,
            bonusQuestionChance: 0.05,
            winThreshold: WinThresholdPayload(minimumAccuracy: 0.6),
            rewards: RewardRulePayload(
                progressionXPPerCorrectCappedAt: 50,
                bossCorrectXPOverride: 30,
                bonusQuestionExtraXPMultiplier: 2,
                bonusQuestionHPBonus: 10,
                perfectBattleXPMultiplier: 3,
                perfectBattleHPBonus: 20
            ),
            penalties: PenaltyRulePayload(
                normalWrongAnswerHP: 10,
                bossWrongAnswerHP: 20
            )
        ),
        cases: []
    )

    public init(
        phase: Phase = .launching,
        contractBundle: NativeContractBundle,
        battleFixture: BattleFixtureBundle? = nil,
        sessionStore: FileSessionStore? = nil,
        settingsStore: UserSettingsStore? = nil,
        aiConfigurationStore: AIProviderConfigurationStore? = nil
    ) {
        self.phase = phase
        self.contractBundle = contractBundle
        self.userSettings = UserSettings()
        self.manualSaveSlots = []
        self.encounterCatalog = StageEncounterCatalog(bundle: contractBundle)
        self.guestBattleCatalog = GuestBattleCatalog(bundle: contractBundle)
        self.battleFixture = battleFixture ?? AppStore.defaultBattleFixture
        self.sessionStore = sessionStore
        self.settingsStore = settingsStore
        self.aiConfigurationStore = aiConfigurationStore
    }

    public var collectionGuestCount: Int {
        contractBundle.guestsEn.count
    }

    public var hasActiveSession: Bool {
        activeSession != nil
    }

    public var strings: AppStrings {
        AppStrings(language: userSettings.preferences.language)
    }

    public var preferredAIProvider: AIProvider {
        AIProvider(rawValue: userSettings.preferredAIProviderIdentifier ?? "") ?? .openAI
    }

    public var collectionEntries: [CollectionEntry] {
        let guests = LocalizedGuestCatalog(bundle: contractBundle).guests(
            preferredLocaleIdentifier: userSettings.preferences.language.rawValue
        )
        let capturedGuestIDs = activeSession?.collection.capturedGuestIDs ?? []

        return guests
            .map {
                CollectionEntry(
                    id: $0.id,
                    displayName: $0.displayName,
                    title: $0.title,
                    stage: $0.stage,
                    questionCount: $0.questions.count,
                    isCaptured: capturedGuestIDs.contains($0.id)
                )
            }
            .sorted {
                ($0.stage ?? .max, $0.displayName) < ($1.stage ?? .max, $1.displayName)
            }
    }

    public var activeBattle: BattleState? {
        activeSession?.battle
    }

    public var currentEncounterGuest: StageEncounterGuest? {
        guard
            let activeSession,
            let guestID = activeSession.overworld.activeEncounter?.guestID
        else {
            return nil
        }

        return encounterCatalog.guests(
            for: activeSession.currentStage,
            preferredLocaleIdentifier: userSettings.preferences.language.rawValue
        ).first(where: { $0.id == guestID })
    }

    var currentEncounterProfile: GuestBattleProfile? {
        guard let guestID = activeSession?.overworld.activeEncounter?.guestID else {
            return nil
        }

        return guestBattleCatalog.profile(
            for: guestID,
            preferredLocaleIdentifier: userSettings.preferences.language.rawValue
        )
    }

    public var currentEncounterGuestTitle: String? {
        currentEncounterProfile?.title
    }

    public var currentEncounterGuestEpisodeURL: URL? {
        guard let episodeURL = currentEncounterProfile?.episodeURL else {
            return nil
        }

        return URL(string: episodeURL)
    }

    public var currentPrototypeMap: OverworldMapDefinition? {
        let stageGuests = encounterCatalog.guests(
            for: activeSession?.currentStage ?? 1,
            preferredLocaleIdentifier: userSettings.preferences.language.rawValue
        )
        let capturedGuestIDs = activeSession?.collection.capturedGuestIDs ?? []
        let visibleGuests = stageGuests
            .filter { !capturedGuestIDs.contains($0.id) }
            .map {
                OverworldNPCDescriptor(
                    id: $0.id,
                    displayName: $0.displayName,
                    tile: TilePosition(x: 10, y: 4)
                )
            }

        return .stageOnePrototype(encounterGuests: visibleGuests)
    }

    public func bootstrap() throws {
        if let settingsStore, let settings = try? settingsStore.load() {
            userSettings = settings
        }
        if let sessionStore, let snapshot = try? sessionStore.load(from: .autosave) {
            activeSession = snapshot
        }
        refreshManualSaveSlots()
        phase = .home
    }

    public static func preview(contractBundle: NativeContractBundle) -> AppStore {
        let store = AppStore(phase: .home, contractBundle: contractBundle)
        try? store.bootstrap()
        return store
    }

    public func openCollection() { phase = .collection }
    public func openSaveSlots() { phase = .saveSlots }
    public func openSettings() { phase = .settings }
    public func openAIConfiguration() { phase = .aiConfiguration }

    public func continueGame() {
        if activeSession == nil {
            activeSession = .newGame(playerName: "Player")
        }
        restorePhaseFromSession()
        persistAutosave()
    }

    public func startNewGame(playerName: String = "Player") {
        activeSession = .newGame(playerName: playerName)
        restorePhaseFromSession()
        persistAutosave()
    }

    public func updatePreferences(_ preferences: AppPreferences) {
        userSettings.preferences = preferences
        persistSettings()
    }

    public func updatePreferredAIProviderIdentifier(_ identifier: String?) {
        userSettings.preferredAIProviderIdentifier = identifier
        persistSettings()
    }

    public func aiConfiguration(for provider: AIProvider) throws -> AIProviderConfiguration {
        try aiConfigurationStore?.loadConfiguration(for: provider) ?? .default(for: provider)
    }

    public func apiKey(for provider: AIProvider) throws -> String? {
        try aiConfigurationStore?.loadAPIKey(for: provider)
    }

    public func saveAIProviderConfiguration(
        provider: AIProvider,
        baseURLString: String,
        modelIdentifier: String,
        apiKey: String
    ) throws {
        let defaultProfile = AIProviderProfile.defaultProfile(for: provider)
        let normalizedBaseURLString = baseURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        let configuration = AIProviderConfiguration(
            profile: AIProviderProfile(
                provider: provider,
                displayName: defaultProfile.displayName,
                baseURL: URL(string: normalizedBaseURLString) ?? defaultProfile.baseURL,
                modelIdentifier: modelIdentifier.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        )

        if let aiConfigurationStore {
            try aiConfigurationStore.saveConfiguration(configuration, apiKey: apiKey)
        } else {
            _ = try configuration.validated()
        }

        updatePreferredAIProviderIdentifier(provider.rawValue)
    }

    public func saveGame(to slot: SaveSlot) {
        guard let sessionStore, let activeSession else { return }
        try? sessionStore.save(activeSession, to: slot)
        refreshManualSaveSlots()
    }

    public func loadGame(from slot: SaveSlot) {
        guard let sessionStore, let snapshot = try? sessionStore.load(from: slot) else { return }
        activeSession = snapshot
        refreshManualSaveSlots()
        restorePhaseFromSession()
    }

    public func deleteGame(in slot: SaveSlot) {
        guard let sessionStore else { return }
        try? sessionStore.delete(slot)
        refreshManualSaveSlots()
    }

    public func saveSummary(for slot: SaveSlot) -> SaveSlotSummary? {
        if slot == .autosave {
            return try? sessionStore?.summary(for: .autosave)
        }

        return manualSaveSlots.first(where: { $0.slot == slot })
    }

    public func updateOverworld(_ overworld: OverworldState) {
        guard var activeSession else { return }
        activeSession.overworld = overworld
        self.activeSession = activeSession
        persistAutosave()
    }

    public func presentEncounter(guestID: String) {
        guard var activeSession else { return }
        activeSession.overworld.activeEncounter = ActiveEncounter(guestID: guestID)
        self.activeSession = activeSession
        phase = .encounter
        persistAutosave()
    }

    public func dismissEncounter() {
        guard var activeSession else { return }
        activeSession.overworld.activeEncounter = nil
        self.activeSession = activeSession
        phase = .overworld
        persistAutosave()
    }

    public func startBattle() {
        guard
            var activeSession,
            let guestID = activeSession.overworld.activeEncounter?.guestID,
            let profile = guestBattleCatalog.profile(
                for: guestID,
                preferredLocaleIdentifier: userSettings.preferences.language.rawValue
            )
        else {
            return
        }

        activeSession.battle = BattleSessionFactory.make(
            guest: profile,
            player: activeSession.player,
            bossGuestNames: battleFixture.rules.bossGuestNames,
            questionCount: battleFixture.rules.defaultQuestionCount,
            bonusIndex: battleBonusIndex(for: guestID, questionCount: battleFixture.rules.defaultQuestionCount)
        )
        self.activeSession = activeSession
        phase = .battle
        persistAutosave()
    }

    public func submitBattleAnswer(_ index: Int) {
        guard var activeSession, let battle = activeSession.battle else { return }
        activeSession.battle = battleRuntime.submit(answerIndex: index, to: battle)
        self.activeSession = activeSession
        phase = .battle
        persistAutosave()
    }

    public func advanceBattle() {
        guard var activeSession, let battle = activeSession.battle else { return }
        activeSession.battle = battleRuntime.advance(battle)
        self.activeSession = activeSession
        phase = activeSession.battle?.phase == .result ? .battleResult : .battle
        persistAutosave()
    }

    public func retryBattle() {
        guard var activeSession, let battle = activeSession.battle else { return }
        activeSession.battle = battleRuntime.retry(battle)
        self.activeSession = activeSession
        phase = .battle
        persistAutosave()
    }

    public func finishBattleResult() {
        guard var activeSession, let battle = activeSession.battle, battle.phase == .result else {
            return
        }

        activeSession.player.xp += battle.xpGained
        activeSession.player.hp = battle.playerCurrentHP
        activeSession.player.maxHP = battle.playerMaxHP

        if battle.won == true {
            activeSession.collection.capture(guestID: battle.guest.id)
        }

        activeSession.battle = nil
        activeSession.overworld.activeEncounter = nil
        self.activeSession = activeSession
        phase = .overworld
        persistAutosave()
    }

    public func returnHome() { phase = .home }

    private func persistAutosave() {
        guard let sessionStore, let activeSession else { return }
        try? sessionStore.save(activeSession, to: .autosave)
    }

    private func persistSettings() {
        guard let settingsStore else { return }
        try? settingsStore.save(userSettings)
    }

    private func refreshManualSaveSlots() {
        guard let sessionStore else {
            manualSaveSlots = []
            return
        }

        manualSaveSlots = (try? sessionStore.listSlots()) ?? []
    }

    private var battleRuntime: BattleRuntime {
        BattleRuntime(rules: battleFixture.rules)
    }

    private func restorePhaseFromSession() {
        if activeSession?.battle?.phase == .result {
            phase = .battleResult
        } else if activeSession?.battle != nil {
            phase = .battle
        } else if activeSession?.overworld.activeEncounter != nil {
            phase = .encounter
        } else {
            phase = .overworld
        }
    }

    private func battleBonusIndex(for guestID: String, questionCount: Int) -> Int? {
        guard questionCount > 0 else {
            return nil
        }

        let checksum = guestID.unicodeScalars.reduce(0) { partialResult, scalar in
            ((partialResult * 31) + Int(scalar.value)) % 1000
        }
        let roll = Double(checksum) / 1000.0
        guard roll < battleFixture.rules.bonusQuestionChance else {
            return nil
        }

        return checksum % questionCount
    }
}
