import PokeLennyContent
import PokeLennyDomain

public struct BattleRuntime: Sendable {
    public let rules: BattleRulesPayload

    public init(rules: BattleRulesPayload) {
        self.rules = rules
    }

    public func submit(answerIndex: Int, to state: BattleState) -> BattleState {
        guard
            state.phase == .question,
            state.questions.indices.contains(state.currentQuestionIndex)
        else {
            return state
        }

        let question = state.questions[state.currentQuestionIndex]
        let wasCorrect = answerIndex == question.correctAnswerIndex
        let xpPerCorrect = xpPerCorrect(for: state)

        var next = state
        next.selectedAnswerIndex = answerIndex
        next.lastAnswerWasCorrect = wasCorrect
        next.phase = .feedback

        let xpDelta: Int
        let hpDelta: Int

        if wasCorrect {
            next.correctAnswers += 1
            xpDelta = xpPerCorrect + (question.isBonus ? xpPerCorrect * rules.rewards.bonusQuestionExtraXPMultiplier : 0)
            let bonusHP = question.isBonus ? rules.rewards.bonusQuestionHPBonus : 0
            let healedHP = min(next.playerMaxHP, next.playerCurrentHP + bonusHP)
            hpDelta = healedHP - next.playerCurrentHP
            next.playerCurrentHP = healedHP
            next.xpGained += xpDelta
            next.hpGained += max(0, hpDelta)
        } else {
            next.wrongAnswers += 1
            let penalty = state.guest.isBoss ? rules.penalties.bossWrongAnswerHP : rules.penalties.normalWrongAnswerHP
            let damagedHP = max(0, next.playerCurrentHP - penalty)
            hpDelta = damagedHP - next.playerCurrentHP
            xpDelta = 0
            next.playerCurrentHP = damagedHP
        }

        next.questionResults.append(
            BattleQuestionResult(
                questionID: question.id,
                selectedAnswerIndex: answerIndex,
                wasCorrect: wasCorrect,
                isBonus: question.isBonus,
                xpDelta: xpDelta,
                hpDelta: hpDelta
            )
        )

        return next
    }

    public func advance(_ state: BattleState) -> BattleState {
        guard state.phase == .feedback else {
            return state
        }

        if state.currentQuestionIndex + 1 < state.questions.count {
            var next = state
            next.currentQuestionIndex += 1
            next.selectedAnswerIndex = nil
            next.lastAnswerWasCorrect = nil
            next.phase = .question
            return next
        }

        return finalize(state)
    }

    public func retry(_ state: BattleState) -> BattleState {
        BattleState(
            guest: state.guest,
            playerLevel: state.playerLevel,
            questions: state.questions,
            playerStartingHP: state.playerStartingHP,
            playerCurrentHP: state.playerStartingHP,
            playerMaxHP: state.playerMaxHP
        )
    }

    private func finalize(_ state: BattleState) -> BattleState {
        var next = state
        let totalQuestions = max(1, next.questions.count)
        let accuracy = Double(next.correctAnswers) / Double(totalQuestions)
        let xpPerCorrect = xpPerCorrect(for: next)
        let won = accuracy >= rules.winThreshold.minimumAccuracy
        let perfectBattle = won && next.wrongAnswers == 0

        if perfectBattle {
            let extraXP = xpPerCorrect * rules.rewards.perfectBattleXPMultiplier
            let healedHP = min(next.playerMaxHP, next.playerCurrentHP + rules.rewards.perfectBattleHPBonus)
            let hpBonus = healedHP - next.playerCurrentHP
            next.xpGained += extraXP
            next.hpGained += max(0, hpBonus)
            next.playerCurrentHP = healedHP
        }

        next.won = won
        next.perfectBattle = perfectBattle
        next.phase = .result
        next.selectedAnswerIndex = nil
        next.lastAnswerWasCorrect = nil
        next.resolution = BattleResolution(
            won: won,
            accuracy: accuracy,
            perfectBattle: perfectBattle,
            rewards: BattleRewardSummary(
                xpGained: next.xpGained,
                hpGained: next.hpGained
            )
        )
        return next
    }

    private func xpPerCorrect(for state: BattleState) -> Int {
        if state.guest.isBoss {
            return rules.rewards.bossCorrectXPOverride
        }

        let scaledXP = 10 + 5 * (max(1, state.playerLevel) - 1)
        return min(scaledXP, rules.rewards.progressionXPPerCorrectCappedAt)
    }
}
