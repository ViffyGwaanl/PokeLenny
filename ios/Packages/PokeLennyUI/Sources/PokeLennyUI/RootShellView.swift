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
            case .collection:
                CollectionView(store: store)
            case .settings:
                SettingsView(store: store)
            case .aiConfiguration:
                AIConfigurationView(store: store)
            case .overworldPlaceholder:
                OverworldPlaceholderView()
            }
        }
    }
}
