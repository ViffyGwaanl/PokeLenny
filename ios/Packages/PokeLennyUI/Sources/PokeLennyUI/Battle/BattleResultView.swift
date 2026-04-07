import SwiftUI
import PokeLennyDomain

public struct BattleResultView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        let strings = store.strings

        if let battle = store.activeBattle {
            GeometryReader { geometry in
                ScrollView {
                    Group {
                        if geometry.size.width >= 900 {
                            HStack(alignment: .top, spacing: 24) {
                                resultSummary(battle: battle, strings: strings)
                                resultMetrics(battle: battle, strings: strings)
                                    .frame(width: 320)
                            }
                        } else {
                            VStack(spacing: 20) {
                                resultSummary(battle: battle, strings: strings)
                                resultMetrics(battle: battle, strings: strings)
                            }
                        }
                    }
                    .frame(maxWidth: 1000)
                    .padding(24)
                }
            }
        } else {
            ProgressView(strings.language == .english ? "Loading result…" : "正在加载结果…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func signedHPDelta(for battle: BattleState) -> String {
        let delta = battle.playerCurrentHP - battle.playerStartingHP
        return delta >= 0 ? "+\(delta)" : "\(delta)"
    }

    private func resultSummary(battle: BattleState, strings: AppStrings) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text((battle.won == true) ? strings.victory : strings.defeat)
                .font(.largeTitle.bold())
            Text(battle.guest.displayName)
                .font(.title3.weight(.semibold))
            if battle.perfectBattle {
                Text(strings.perfectBattle)
                    .font(.headline.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.green.opacity(0.18), in: Capsule())
            }
            HStack(spacing: 12) {
                if battle.won == false {
                    Button(strings.retry) {
                        store.retryBattle()
                    }
                    .buttonStyle(.borderedProminent)
                }

                Button(strings.continueTitle) {
                    store.finishBattleResult()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func resultMetrics(battle: BattleState, strings: AppStrings) -> some View {
        VStack(spacing: 12) {
            ResultMetric(title: strings.correctLabel, value: "\(battle.correctAnswers)")
            ResultMetric(title: strings.wrongLabel, value: "\(battle.wrongAnswers)")
            ResultMetric(title: strings.xpLabel, value: "+\(battle.xpGained)")
            ResultMetric(title: strings.hpLabel, value: signedHPDelta(for: battle))
            if let accuracy = battle.resolution?.accuracy {
                ResultMetric(title: strings.accuracyLabel, value: "\(Int((accuracy * 100).rounded()))%")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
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
