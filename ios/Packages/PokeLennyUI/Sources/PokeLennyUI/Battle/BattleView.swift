import SwiftUI
import PokeLennyDomain

public struct BattleView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        if let battle = store.activeBattle, let question = currentQuestion(in: battle) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    BattleHeaderCard(battle: battle)
                    BattleQuestionCard(
                        battle: battle,
                        question: question,
                        onSelect: store.submitBattleAnswer
                    )
                    if battle.phase == .feedback {
                        BattleFeedbackCard(
                            explanation: question.explanation,
                            answeredCorrectly: battle.lastAnswerWasCorrect == true,
                            onContinue: store.advanceBattle
                        )
                    }
                }
                .padding(24)
            }
        } else {
            ProgressView("Preparing battle…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func currentQuestion(in battle: BattleState) -> BattleQuestionSnapshot? {
        guard battle.questions.indices.contains(battle.currentQuestionIndex) else {
            return nil
        }

        return battle.questions[battle.currentQuestionIndex]
    }
}

private struct BattleHeaderCard: View {
    let battle: BattleState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(battle.guest.displayName)
                .font(.largeTitle.bold())
            HStack {
                BattleMetric(title: "HP", value: "\(battle.playerCurrentHP)/\(battle.playerMaxHP)")
                BattleMetric(title: "XP", value: "+\(battle.xpGained)")
                BattleMetric(title: "Question", value: "\(battle.currentQuestionIndex + 1)/\(battle.questions.count)")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

private struct BattleQuestionCard: View {
    let battle: BattleState
    let question: BattleQuestionSnapshot
    let onSelect: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(question.prompt)
                .font(.title3.weight(.semibold))
            if question.isBonus {
                Text("Bonus Question")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.orange.opacity(0.18), in: Capsule())
            }
            ForEach(Array(question.choices.enumerated()), id: \.offset) { index, choice in
                Button(choice) {
                    onSelect(index)
                }
                .buttonStyle(.borderedProminent)
                .tint(buttonTint(for: index))
                .disabled(battle.phase != .question)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func buttonTint(for index: Int) -> Color {
        guard battle.phase == .feedback else {
            return .blue
        }

        if index == question.correctAnswerIndex {
            return .green
        }

        if index == battle.selectedAnswerIndex {
            return .red
        }

        return .blue
    }
}

private struct BattleFeedbackCard: View {
    let explanation: String
    let answeredCorrectly: Bool
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(answeredCorrectly ? "Correct" : "Not quite")
                .font(.headline.weight(.semibold))
            Text(explanation)
                .foregroundStyle(.secondary)
            Button("Continue") {
                onContinue()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

private struct BattleMetric: View {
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
