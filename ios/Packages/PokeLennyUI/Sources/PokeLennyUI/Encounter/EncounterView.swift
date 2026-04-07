import SwiftUI

public struct EncounterView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        let episodeURL = store.currentEncounterGuestEpisodeURL
        let strings = store.strings

        GeometryReader { geometry in
            ScrollView {
                Group {
                    if geometry.size.width >= 900 {
                        HStack(alignment: .top, spacing: 24) {
                            encounterDetails(strings: strings)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            encounterActions(strings: strings, episodeURL: episodeURL)
                                .frame(width: 320)
                        }
                    } else {
                        VStack(spacing: 24) {
                            encounterDetails(strings: strings)
                            encounterActions(strings: strings, episodeURL: episodeURL)
                        }
                    }
                }
                .frame(maxWidth: 1000, alignment: .leading)
                .padding(24)
            }
        }
    }

    private func encounterDetails(strings: AppStrings) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(store.currentEncounterGuest?.displayName ?? "Encounter")
                .font(.largeTitle.bold())
            if let title = store.currentEncounterGuestTitle {
                Text(title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Text(strings.encounterPrompt)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func encounterActions(strings: AppStrings, episodeURL: URL?) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Button(strings.startBattle) {
                store.startBattle()
            }
            .buttonStyle(.borderedProminent)

            if let episodeURL {
                Link(strings.openEpisode, destination: episodeURL)
                    .buttonStyle(.bordered)
            }

            Button(strings.backToMap) {
                store.dismissEncounter()
            }
            .buttonStyle(.bordered)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}
