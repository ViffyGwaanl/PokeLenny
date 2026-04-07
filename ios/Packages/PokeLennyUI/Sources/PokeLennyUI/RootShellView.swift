import SwiftUI
import PokeLennyGameKit

public struct RootShellView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        Group {
            switch store.phase {
            case .launching, .home:
                HomeView(store: store)
            case .saveSlots:
                HomeView(store: store)
            case .collection:
                CollectionView(store: store)
            case .settings:
                SettingsView(store: store)
            case .aiConfiguration:
                AIConfigurationView(store: store)
            case .overworld:
                if let activeSession = store.activeSession, let map = store.currentPrototypeMap {
                    OverworldView(
                        map: map,
                        state: activeSession.overworld,
                        onStateChange: store.updateOverworld,
                        onEncounter: store.presentEncounter
                    )
                } else {
                    HomeView(store: store)
                }
            case .encounter:
                EncounterView(store: store)
            case .battle:
                BattleView(store: store)
            case .battleResult:
                BattleResultView(store: store)
            }
        }
    }
}
