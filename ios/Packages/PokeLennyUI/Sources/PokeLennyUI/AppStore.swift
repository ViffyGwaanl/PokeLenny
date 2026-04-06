import Observation
import PokeLennyContent
import PokeLennyDomain
import PokeLennyGameKit
import PokeLennyPersistence

@MainActor
@Observable
public final class AppStore {
    public enum Phase: Equatable {
        case launching
        case home
        case collection
        case settings
        case aiConfiguration
        case overworld
        case encounter
    }

    public private(set) var phase: Phase
    public private(set) var contractBundle: NativeContractBundle
    public private(set) var activeSession: SessionSnapshot?
    public private(set) var encounterCatalog: StageEncounterCatalog
    private let sessionStore: FileSessionStore?

    public init(
        phase: Phase = .launching,
        contractBundle: NativeContractBundle,
        sessionStore: FileSessionStore? = nil
    ) {
        self.phase = phase
        self.contractBundle = contractBundle
        self.encounterCatalog = StageEncounterCatalog(bundle: contractBundle)
        self.sessionStore = sessionStore
    }

    public var collectionGuestCount: Int {
        contractBundle.guestsEn.count
    }

    public var hasActiveSession: Bool {
        activeSession != nil
    }

    public var currentEncounterGuest: StageEncounterGuest? {
        guard
            let activeSession,
            let guestID = activeSession.overworld.activeEncounter?.guestID
        else {
            return nil
        }

        return encounterCatalog.guests(for: activeSession.currentStage).first(where: { $0.id == guestID })
    }

    public var currentPrototypeMap: OverworldMapDefinition? {
        let stageGuests = encounterCatalog.guests(for: activeSession?.currentStage ?? 1)
        guard let guest = stageGuests.first(where: { $0.id == "guest-elena-verna" }) ?? stageGuests.first else {
            return nil
        }

        return .stageOnePrototype(
            encounterGuest: OverworldNPCDescriptor(
                id: guest.id,
                displayName: guest.displayName,
                tile: TilePosition(x: 10, y: 4)
            )
        )
    }

    public func bootstrap() throws {
        if let sessionStore, let snapshot = try? sessionStore.load(from: .autosave) {
            activeSession = snapshot
        }
        phase = .home
    }

    public static func preview(contractBundle: NativeContractBundle) -> AppStore {
        let store = AppStore(phase: .home, contractBundle: contractBundle)
        try? store.bootstrap()
        return store
    }

    public func openCollection() { phase = .collection }
    public func openSettings() { phase = .settings }
    public func openAIConfiguration() { phase = .aiConfiguration }
    public func continueGame() {
        if activeSession == nil {
            activeSession = .newGame(playerName: "Player")
        }
        persistAutosave()
        phase = .overworld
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

    public func returnHome() { phase = .home }

    private func persistAutosave() {
        guard let sessionStore, let activeSession else { return }
        try? sessionStore.save(activeSession, to: .autosave)
    }
}
