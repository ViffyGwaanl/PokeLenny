import SwiftUI

public struct CollectionView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        VStack(spacing: 16) {
            Text("Collection")
                .font(.title.bold())
            Text("Guests loaded: \(store.collectionGuestCount)")
                .foregroundStyle(.secondary)
            Text("Captured: \(store.activeSession?.collection.capturedGuestIDs.count ?? 0)")
                .foregroundStyle(.secondary)
            Button("Back") {
                store.returnHome()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }
}
