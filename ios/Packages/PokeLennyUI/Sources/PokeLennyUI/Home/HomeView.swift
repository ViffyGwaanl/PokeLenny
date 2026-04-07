import SwiftUI

public struct HomeView: View {
    @Bindable private var store: AppStore
    @State private var isPresentingNewGameConfirmation = false

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        let strings = store.strings

        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(strings.homeTitle)
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                    Text(strings.homeSubtitle)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                if let session = store.activeSession {
                    SessionSummaryCard(
                        strings: strings,
                        title: strings.currentSession,
                        playerName: session.playerName,
                        stage: session.currentStage,
                        level: session.player.level,
                        capturedCount: session.collection.capturedGuestIDs.count
                    )
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
                    ActionCard(title: store.hasActiveSession ? strings.continueGame : strings.newGame, action: {
                        store.continueGame()
                    })

                    if store.hasActiveSession {
                        ActionCard(title: strings.newGame, action: {
                            isPresentingNewGameConfirmation = true
                        })
                    }

                    ActionCard(title: strings.saveSlots, action: {
                        store.openSaveSlots()
                    })
                    ActionCard(title: strings.collection, action: {
                        store.openCollection()
                    })
                    ActionCard(title: strings.settings, action: {
                        store.openSettings()
                    })
                }
            }
            .padding(24)
        }
        .background(
            LinearGradient(
                colors: [Color.orange.opacity(0.18), Color.blue.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
        .alert(strings.confirmNewGameTitle, isPresented: $isPresentingNewGameConfirmation) {
            Button(strings.confirmStartNewGame, role: .destructive) {
                store.startNewGame()
            }
            Button(strings.cancel, role: .cancel) {
            }
        } message: {
            Text(strings.confirmNewGameMessage)
        }
    }
}

private struct SessionSummaryCard: View {
    let strings: AppStrings
    let title: String
    let playerName: String
    let stage: Int
    let level: Int
    let capturedCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.secondary)
            Text(playerName)
                .font(.title.bold())
            HStack {
                SummaryMetric(title: strings.stageLabel, value: "\(stage)")
                SummaryMetric(title: strings.levelLabel, value: "\(level)")
                SummaryMetric(title: strings.capturedLabel, value: "\(capturedCount)")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

private struct SummaryMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct ActionCard: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 72)
                .padding(.horizontal, 16)
        }
        .buttonStyle(.borderedProminent)
        .tint(.primary)
    }
}
