import SwiftUI
import PokeLennyGameKit

public struct RootShellView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.orange.opacity(0.12), Color.blue.opacity(0.08), Color.white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            phaseContent
                .frame(
                    maxWidth: store.phase == .overworld ? .infinity : 1100,
                    maxHeight: .infinity,
                    alignment: .top
                )
        }
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch store.phase {
        case .launching, .home:
            HomeView(store: store)
        case .saveSlots:
            SaveSlotsView(store: store)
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
