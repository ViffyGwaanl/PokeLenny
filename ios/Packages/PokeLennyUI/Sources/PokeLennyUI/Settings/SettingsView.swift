import SwiftUI

public struct SettingsView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        VStack(spacing: 16) {
            Text("Settings")
                .font(.title.bold())
            Button("AI Configuration") {
                store.openAIConfiguration()
            }
            Button("Back") {
                store.returnHome()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }
}
