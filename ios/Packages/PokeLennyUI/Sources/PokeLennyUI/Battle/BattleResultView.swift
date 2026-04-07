import SwiftUI
import PokeLennyDomain

public struct BattleResultView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        if let battle = store.activeBattle {
            VStack(spacing: 20) {
                Text((battle.won == true) ? "Victory" : "Defeat")
                    .font(.largeTitle.bold())
                Text(battle.guest.displayName)
                    .font(.title3.weight(.semibold))
                if battle.perfectBattle {
                    Text("Perfect Battle")
                        .font(.headline.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.green.opacity(0.18), in: Capsule())
                }
                VStack(spacing: 12) {
                    ResultMetric(title: "Correct", value: "\(battle.correctAnswers)")
                    ResultMetric(title: "Wrong", value: "\(battle.wrongAnswers)")
                    ResultMetric(title: "XP", value: "+\(battle.xpGained)")
                    ResultMetric(title: "HP", value: signedHPDelta(for: battle))
                    if let accuracy = battle.resolution?.accuracy {
                        ResultMetric(title: "Accuracy", value: "\(Int((accuracy * 100).rounded()))%")
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))

                if battle.won == false {
                    Button("Retry") {
                        store.retryBattle()
                    }
                    .buttonStyle(.borderedProminent)
                }

                Button("Continue") {
                    store.finishBattleResult()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ProgressView("Loading result…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func signedHPDelta(for battle: BattleState) -> String {
        let delta = battle.playerCurrentHP - battle.playerStartingHP
        return delta >= 0 ? "+\(delta)" : "\(delta)"
    }
}

private struct ResultMetric: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
}
