import SwiftUI

public struct EncounterView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        let episodeURL = store.currentEncounterGuestEpisodeURL

        VStack(spacing: 20) {
            Text(store.currentEncounterGuest?.displayName ?? "Encounter")
                .font(.largeTitle.bold())
            if let title = store.currentEncounterGuestTitle {
                Text(title)
                    .font(.title3.weight(.semibold))
            }
            Text("Ready to prove your product knowledge?")
                .foregroundStyle(.secondary)
            Button("Start Battle") {
                store.startBattle()
            }
            .buttonStyle(.borderedProminent)
            if let url = episodeURL {
                Link("Open Episode", destination: url)
            }
            Button("Back To Map") {
                store.dismissEncounter()
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }
}
