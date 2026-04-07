import PokeLennyContent
import PokeLennyDomain

public enum BattleSessionFactory {
    public static func make(
        guest: GuestBattleProfile,
        player: PlayerState,
        bossGuestNames: [String],
        questionCount: Int,
        bonusIndex: Int? = nil
    ) -> BattleState {
        let selectedQuestions = makeQuestions(
            from: guest.questions,
            questionCount: questionCount,
            bonusIndex: bonusIndex
        )

        return BattleState(
            guest: BattleGuestSnapshot(
                id: guest.id,
                displayName: guest.displayName,
                title: guest.title,
                avatarPath: guest.avatarPath,
                episodeURL: guest.episodeURL,
                episodeTitle: guest.episodeTitle,
                isBoss: bossGuestNames.contains(guest.displayName)
            ),
            playerLevel: player.level,
            questions: selectedQuestions,
            playerStartingHP: player.hp,
            playerCurrentHP: player.hp,
            playerMaxHP: player.maxHP
        )
    }

    private static func makeQuestions(
        from questions: [GuestQuestionPayload],
        questionCount: Int,
        bonusIndex: Int?
    ) -> [BattleQuestionSnapshot] {
        guard !questions.isEmpty, questionCount > 0 else {
            return []
        }

        return (0..<questionCount).map { index in
            let question = questions[index % questions.count]
            return BattleQuestionSnapshot(
                id: question.id,
                prompt: question.prompt,
                choices: question.choices,
                correctAnswerIndex: question.choices.firstIndex(of: question.answer) ?? 0,
                explanation: question.explanation,
                difficulty: question.difficulty,
                isBonus: bonusIndex == index
            )
        }
    }
}
