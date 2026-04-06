import Observation
import PokeLennyContent

@MainActor
@Observable
public final class AppStore {
    public enum Phase: Equatable {
        case launching
        case home
        case collection
        case settings
        case aiConfiguration
        case overworldPlaceholder
    }

    public private(set) var phase: Phase
    public private(set) var contractBundle: NativeContractBundle

    public init(phase: Phase = .launching, contractBundle: NativeContractBundle) {
        self.phase = phase
        self.contractBundle = contractBundle
    }

    public var collectionGuestCount: Int {
        contractBundle.guestsEn.count
    }

    public static func preview(contractBundle: NativeContractBundle) -> AppStore {
        AppStore(phase: .home, contractBundle: contractBundle)
    }

    public func openCollection() { phase = .collection }
    public func openSettings() { phase = .settings }
    public func openAIConfiguration() { phase = .aiConfiguration }
    public func continueGame() { phase = .overworldPlaceholder }
    public func returnHome() { phase = .home }
}
