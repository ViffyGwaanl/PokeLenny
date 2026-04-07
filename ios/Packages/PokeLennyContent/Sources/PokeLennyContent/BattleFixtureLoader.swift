import Foundation

public struct BattleFixtureBundle: Codable, Equatable, Sendable {
    public let rules: BattleRulesPayload
    public let cases: [BattleCasePayload]

    public init(rules: BattleRulesPayload, cases: [BattleCasePayload]) {
        self.rules = rules
        self.cases = cases
    }
}

public struct BattleRulesPayload: Codable, Equatable, Sendable {
    public let bossGuestNames: [String]
    public let defaultQuestionCount: Int
    public let bonusQuestionChance: Double
    public let winThreshold: WinThresholdPayload
    public let rewards: RewardRulePayload
    public let penalties: PenaltyRulePayload

    public init(
        bossGuestNames: [String],
        defaultQuestionCount: Int,
        bonusQuestionChance: Double,
        winThreshold: WinThresholdPayload,
        rewards: RewardRulePayload,
        penalties: PenaltyRulePayload
    ) {
        self.bossGuestNames = bossGuestNames
        self.defaultQuestionCount = defaultQuestionCount
        self.bonusQuestionChance = bonusQuestionChance
        self.winThreshold = winThreshold
        self.rewards = rewards
        self.penalties = penalties
    }
}

public struct WinThresholdPayload: Codable, Equatable, Sendable {
    public let minimumAccuracy: Double

    public init(minimumAccuracy: Double) {
        self.minimumAccuracy = minimumAccuracy
    }
}

public struct RewardRulePayload: Codable, Equatable, Sendable {
    public let progressionXPPerCorrectCappedAt: Int
    public let bossCorrectXPOverride: Int
    public let bonusQuestionExtraXPMultiplier: Int
    public let bonusQuestionHPBonus: Int
    public let perfectBattleXPMultiplier: Int
    public let perfectBattleHPBonus: Int

    enum CodingKeys: String, CodingKey {
        case progressionXPPerCorrectCappedAt = "progressionXpPerCorrectCappedAt"
        case bossCorrectXPOverride = "bossCorrectXpOverride"
        case bonusQuestionExtraXPMultiplier = "bonusQuestionExtraXpMultiplier"
        case bonusQuestionHPBonus = "bonusQuestionHpBonus"
        case perfectBattleXPMultiplier = "perfectBattleXpMultiplier"
        case perfectBattleHPBonus = "perfectBattleHpBonus"
    }

    public init(
        progressionXPPerCorrectCappedAt: Int,
        bossCorrectXPOverride: Int,
        bonusQuestionExtraXPMultiplier: Int,
        bonusQuestionHPBonus: Int,
        perfectBattleXPMultiplier: Int,
        perfectBattleHPBonus: Int
    ) {
        self.progressionXPPerCorrectCappedAt = progressionXPPerCorrectCappedAt
        self.bossCorrectXPOverride = bossCorrectXPOverride
        self.bonusQuestionExtraXPMultiplier = bonusQuestionExtraXPMultiplier
        self.bonusQuestionHPBonus = bonusQuestionHPBonus
        self.perfectBattleXPMultiplier = perfectBattleXPMultiplier
        self.perfectBattleHPBonus = perfectBattleHPBonus
    }
}

public struct PenaltyRulePayload: Codable, Equatable, Sendable {
    public let normalWrongAnswerHP: Int
    public let bossWrongAnswerHP: Int

    enum CodingKeys: String, CodingKey {
        case normalWrongAnswerHP = "normalWrongAnswerHp"
        case bossWrongAnswerHP = "bossWrongAnswerHp"
    }

    public init(normalWrongAnswerHP: Int, bossWrongAnswerHP: Int) {
        self.normalWrongAnswerHP = normalWrongAnswerHP
        self.bossWrongAnswerHP = bossWrongAnswerHP
    }
}

public struct BattleCasePayload: Codable, Equatable, Sendable {
    public let id: String
    public let playerLevel: Int
    public let guestName: String
    public let isBossBattle: Bool
    public let playerStartingHP: Int
    public let playerMaxHP: Int
    public let questionResults: [BattleCaseQuestionResultPayload]
    public let correctAnswers: Int
    public let wrongAnswers: Int
    public let accuracy: Double
    public let won: Bool
    public let perfectBattle: Bool
    public let xpPerCorrect: Int
    public let xpGained: Int
    public let hpDelta: Int
}

public struct BattleCaseQuestionResultPayload: Codable, Equatable, Sendable {
    public let correct: Bool
    public let bonus: Bool
}

public struct BattleFixtureLoader: Sendable {
    public var bundleRootURL: URL

    public init(bundleRootURL: URL) {
        self.bundleRootURL = bundleRootURL
    }

    public func load() throws -> BattleFixtureBundle {
        try JSONDecoder().decode(BattleFixtureBundle.self, from: data(for: "fixtures/battle-cases.json"))
    }

    private func data(for relativePath: String) throws -> Data {
        let nestedURL = bundleRootURL.appendingPathComponent(relativePath)
        if FileManager.default.fileExists(atPath: nestedURL.path) {
            return try Data(contentsOf: nestedURL)
        }

        let flattenedURL = bundleRootURL.appendingPathComponent((relativePath as NSString).lastPathComponent)
        return try Data(contentsOf: flattenedURL)
    }
}
