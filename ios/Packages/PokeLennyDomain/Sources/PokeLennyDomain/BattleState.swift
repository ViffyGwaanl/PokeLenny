public enum BattleFlowPhase: String, Codable, Equatable, Sendable {
    case question
    case feedback
    case result
}

public struct BattleQuestionSnapshot: Codable, Equatable, Sendable {
    public var id: String
    public var prompt: String
    public var choices: [String]
    public var correctAnswerIndex: Int
    public var explanation: String
    public var difficulty: String?
    public var isBonus: Bool

    public init(
        id: String,
        prompt: String,
        choices: [String],
        correctAnswerIndex: Int,
        explanation: String,
        difficulty: String? = nil,
        isBonus: Bool = false
    ) {
        self.id = id
        self.prompt = prompt
        self.choices = choices
        self.correctAnswerIndex = correctAnswerIndex
        self.explanation = explanation
        self.difficulty = difficulty
        self.isBonus = isBonus
    }

    public static func fixture(
        id: String,
        correctAnswerIndex: Int = 0,
        isBonus: Bool = false
    ) -> BattleQuestionSnapshot {
        BattleQuestionSnapshot(
            id: id,
            prompt: "Fixture question",
            choices: ["A", "B", "C", "D"],
            correctAnswerIndex: correctAnswerIndex,
            explanation: "Fixture explanation",
            difficulty: "easy",
            isBonus: isBonus
        )
    }
}

public struct BattleGuestSnapshot: Codable, Equatable, Sendable {
    public var id: String
    public var displayName: String
    public var title: String?
    public var avatarPath: String?
    public var episodeURL: String?
    public var episodeTitle: String?
    public var isBoss: Bool

    public init(
        id: String,
        displayName: String,
        title: String? = nil,
        avatarPath: String? = nil,
        episodeURL: String? = nil,
        episodeTitle: String? = nil,
        isBoss: Bool = false
    ) {
        self.id = id
        self.displayName = displayName
        self.title = title
        self.avatarPath = avatarPath
        self.episodeURL = episodeURL
        self.episodeTitle = episodeTitle
        self.isBoss = isBoss
    }
}

public struct BattleQuestionResult: Codable, Equatable, Sendable {
    public var questionID: String
    public var selectedAnswerIndex: Int
    public var wasCorrect: Bool
    public var isBonus: Bool
    public var xpDelta: Int
    public var hpDelta: Int

    public init(
        questionID: String,
        selectedAnswerIndex: Int,
        wasCorrect: Bool,
        isBonus: Bool,
        xpDelta: Int,
        hpDelta: Int
    ) {
        self.questionID = questionID
        self.selectedAnswerIndex = selectedAnswerIndex
        self.wasCorrect = wasCorrect
        self.isBonus = isBonus
        self.xpDelta = xpDelta
        self.hpDelta = hpDelta
    }
}

public struct BattleRewardSummary: Codable, Equatable, Sendable {
    public var xpGained: Int
    public var hpGained: Int
    public var capturedGuestID: String?

    public init(xpGained: Int = 0, hpGained: Int = 0, capturedGuestID: String? = nil) {
        self.xpGained = xpGained
        self.hpGained = hpGained
        self.capturedGuestID = capturedGuestID
    }
}

public struct BattleResolution: Codable, Equatable, Sendable {
    public var won: Bool
    public var accuracy: Double
    public var perfectBattle: Bool
    public var rewards: BattleRewardSummary

    public init(
        won: Bool,
        accuracy: Double,
        perfectBattle: Bool,
        rewards: BattleRewardSummary
    ) {
        self.won = won
        self.accuracy = accuracy
        self.perfectBattle = perfectBattle
        self.rewards = rewards
    }
}

public struct BattleState: Codable, Equatable, Sendable {
    public var guest: BattleGuestSnapshot
    public var playerLevel: Int
    public var questions: [BattleQuestionSnapshot]
    public var currentQuestionIndex: Int
    public var selectedAnswerIndex: Int?
    public var lastAnswerWasCorrect: Bool?
    public var playerStartingHP: Int
    public var playerCurrentHP: Int
    public var playerMaxHP: Int
    public var correctAnswers: Int
    public var wrongAnswers: Int
    public var xpGained: Int
    public var hpGained: Int
    public var questionResults: [BattleQuestionResult]
    public var phase: BattleFlowPhase
    public var won: Bool?
    public var perfectBattle: Bool
    public var resolution: BattleResolution?

    public init(
        guest: BattleGuestSnapshot,
        playerLevel: Int = 1,
        questions: [BattleQuestionSnapshot],
        currentQuestionIndex: Int = 0,
        selectedAnswerIndex: Int? = nil,
        lastAnswerWasCorrect: Bool? = nil,
        playerStartingHP: Int,
        playerCurrentHP: Int,
        playerMaxHP: Int,
        correctAnswers: Int = 0,
        wrongAnswers: Int = 0,
        xpGained: Int = 0,
        hpGained: Int = 0,
        questionResults: [BattleQuestionResult] = [],
        phase: BattleFlowPhase = .question,
        won: Bool? = nil,
        perfectBattle: Bool = false,
        resolution: BattleResolution? = nil
    ) {
        self.guest = guest
        self.playerLevel = playerLevel
        self.questions = questions
        self.currentQuestionIndex = currentQuestionIndex
        self.selectedAnswerIndex = selectedAnswerIndex
        self.lastAnswerWasCorrect = lastAnswerWasCorrect
        self.playerStartingHP = playerStartingHP
        self.playerCurrentHP = playerCurrentHP
        self.playerMaxHP = playerMaxHP
        self.correctAnswers = correctAnswers
        self.wrongAnswers = wrongAnswers
        self.xpGained = xpGained
        self.hpGained = hpGained
        self.questionResults = questionResults
        self.phase = phase
        self.won = won
        self.perfectBattle = perfectBattle
        self.resolution = resolution
    }

    public static func preview(guestID: String) -> BattleState {
        BattleState(
            guest: BattleGuestSnapshot(id: guestID, displayName: guestID),
            playerLevel: 1,
            questions: [.fixture(id: "\(guestID)-q1")],
            playerStartingHP: 100,
            playerCurrentHP: 100,
            playerMaxHP: 100
        )
    }
}
