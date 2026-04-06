import SwiftUI

public struct AIConfigurationView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        VStack(spacing: 16) {
            Text("AI Configuration")
                .font(.title.bold())
            Text("Provider setup lands in the next app-shell step.")
                .foregroundStyle(.secondary)
            Button("Back") {
                store.returnHome()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }
}
