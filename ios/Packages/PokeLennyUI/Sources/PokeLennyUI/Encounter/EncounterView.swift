import SwiftUI

public struct EncounterView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        VStack(spacing: 20) {
            Text(store.currentEncounterGuest?.displayName ?? "Encounter")
                .font(.largeTitle.bold())
            Text("Encounter confirmed. Battle slice lands next.")
                .foregroundStyle(.secondary)
            Button("Back To Map") {
                store.dismissEncounter()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }
}
