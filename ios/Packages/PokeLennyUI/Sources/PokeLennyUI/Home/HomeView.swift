import SwiftUI

public struct HomeView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        VStack(spacing: 16) {
            Text("PokeLenny")
                .font(.largeTitle.bold())
            Text("Apple-native shell")
                .foregroundStyle(.secondary)
            Button("Continue Game") {
                store.continueGame()
            }
            Button("Collection") {
                store.openCollection()
            }
            Button("Settings") {
                store.openSettings()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }
}
