import SwiftUI
import PokeLennyPersistence

public struct SaveSlotsView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        let strings = store.strings

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(strings.saveSlots)
                    .font(.largeTitle.bold())

                SaveSlotCard(
                    strings: strings,
                    title: strings.autosave,
                    summary: store.saveSummary(for: .autosave),
                    canSave: false,
                    locale: locale
                ) {
                    store.loadGame(from: .autosave)
                } onSave: {
                } onDelete: {
                }

                if !store.hasActiveSession {
                    Text(strings.manualSaveHint)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                ForEach([SaveSlot.slot1, .slot2, .slot3], id: \.rawValue) { slot in
                    SaveSlotCard(
                        strings: strings,
                        title: strings.manualSlotTitle(slot),
                        summary: store.saveSummary(for: slot),
                        canSave: store.hasActiveSession,
                        locale: locale
                    ) {
                        store.loadGame(from: slot)
                    } onSave: {
                        store.saveGame(to: slot)
                    } onDelete: {
                        store.deleteGame(in: slot)
                    }
                }

                Button(strings.back) {
                    store.returnHome()
                }
                .buttonStyle(.bordered)
            }
            .padding(24)
        }
    }

    private var locale: Locale {
        switch store.userSettings.preferences.language {
        case .english:
            Locale(identifier: "en_US")
        case .simplifiedChinese:
            Locale(identifier: "zh_Hans")
        }
    }
}

private struct SaveSlotCard: View {
    let strings: AppStrings
    let title: String
    let summary: SaveSlotSummary?
    let canSave: Bool
    let locale: Locale
    let onLoad: () -> Void
    let onSave: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline.weight(.semibold))
            if let summary {
                Text(summary.playerName)
                    .font(.title3.weight(.semibold))
                Text(
                    strings.saveSlotSummary(
                        stage: summary.currentStage,
                        level: summary.playerLevel,
                        hp: summary.playerCurrentHP,
                        captured: summary.capturedGuestCount
                    )
                )
                    .foregroundStyle(.secondary)
                Text(
                    strings.lastUpdated(
                        summary.lastModifiedAt.formatted(
                            Date.FormatStyle(date: .abbreviated, time: .shortened).locale(locale)
                        )
                    )
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
            } else {
                Text(strings.emptySlot)
                    .foregroundStyle(.secondary)
            }

            HStack {
                if summary != nil {
                    Button(strings.load, action: onLoad)
                        .buttonStyle(.borderedProminent)
                }
                if canSave {
                    Button(strings.save, action: onSave)
                        .buttonStyle(.borderedProminent)
                    if summary != nil {
                        Button(strings.delete, role: .destructive, action: onDelete)
                            .buttonStyle(.bordered)
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
