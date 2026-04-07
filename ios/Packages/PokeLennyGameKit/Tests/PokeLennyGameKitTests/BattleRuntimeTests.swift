import Foundation
import Testing
import PokeLennyContent
import PokeLennyDomain
@testable import PokeLennyGameKit

@Test func battleRuntimeMatchesNormalThresholdFixture() throws {
    let fixture = try loadFixture()
    let testCase = try #require(fixture.cases.first(where: { $0.id == "normal-threshold-win" }))

    let runtime = BattleRuntime(rules: fixture.rules)
    let state = runBattle(testCase, runtime: runtime)

    #expect(state.won == testCase.won)
    #expect(state.correctAnswers == testCase.correctAnswers)
    #expect(state.wrongAnswers == testCase.wrongAnswers)
    #expect(state.perfectBattle == testCase.perfectBattle)
    #expect(state.xpGained == testCase.xpGained)
    #expect(state.playerCurrentHP == testCase.playerStartingHP + testCase.hpDelta)
    #expect(state.phase == .result)
}

@Test func battleRuntimeMatchesBonusPerfectFixture() throws {
    let fixture = try loadFixture()
    let testCase = try #require(fixture.cases.first(where: { $0.id == "normal-bonus-perfect" }))

    let runtime = BattleRuntime(rules: fixture.rules)
    let state = runBattle(testCase, runtime: runtime)

    #expect(state.won == testCase.won)
    #expect(state.correctAnswers == testCase.correctAnswers)
    #expect(state.wrongAnswers == testCase.wrongAnswers)
    #expect(state.perfectBattle == testCase.perfectBattle)
    #expect(state.xpGained == testCase.xpGained)
    #expect(state.playerCurrentHP == testCase.playerStartingHP + testCase.hpDelta)
    #expect(state.phase == .result)
}

@Test func battleRuntimeMatchesBossLossFixture() throws {
    let fixture = try loadFixture()
    let testCase = try #require(fixture.cases.first(where: { $0.id == "boss-loss" }))

    let runtime = BattleRuntime(rules: fixture.rules)
    let state = runBattle(testCase, runtime: runtime)

    #expect(state.won == testCase.won)
    #expect(state.correctAnswers == testCase.correctAnswers)
    #expect(state.wrongAnswers == testCase.wrongAnswers)
    #expect(state.perfectBattle == testCase.perfectBattle)
    #expect(state.xpGained == testCase.xpGained)
    #expect(state.playerCurrentHP == testCase.playerStartingHP + testCase.hpDelta)
    #expect(state.phase == .result)
}

@Test func battleSessionFactoryBuildsThreeQuestionDeckAndOptionalBonus() {
    let profile = GuestBattleProfile(
        id: "guest-elena-verna",
        displayName: "Elena Verna",
        title: "Growth Advisor",
        avatarPath: "assets/elena-front.webp",
        episodeURL: nil,
        episodeTitle: nil,
        locale: "en",
        questions: [
            GuestQuestionPayload(id: "q1", prompt: "Q1", choices: ["A", "B", "C", "D"], answer: "A", explanation: "E1"),
            GuestQuestionPayload(id: "q2", prompt: "Q2", choices: ["A", "B", "C", "D"], answer: "A", explanation: "E2"),
            GuestQuestionPayload(id: "q3", prompt: "Q3", choices: ["A", "B", "C", "D"], answer: "A", explanation: "E3"),
            GuestQuestionPayload(id: "q4", prompt: "Q4", choices: ["A", "B", "C", "D"], answer: "A", explanation: "E4"),
            GuestQuestionPayload(id: "q5", prompt: "Q5", choices: ["A", "B", "C", "D"], answer: "A", explanation: "E5")
        ]
    )

    let state = BattleSessionFactory.make(
        guest: profile,
        player: PlayerState(level: 1, xp: 0, hp: 100, maxHP: 100),
        bossGuestNames: ["Brian Balfour"],
        questionCount: 3,
        bonusIndex: 1
    )

    #expect(state.questions.count == 3)
    #expect(state.questions.filter { $0.isBonus }.count == 1)
    #expect(state.questions[1].isBonus == true)
    #expect(state.guest.isBoss == false)
}

@Test func battleRuntimeRetryResetsProgressToStartingSnapshot() throws {
    let fixture = try loadFixture()
    let testCase = try #require(fixture.cases.first(where: { $0.id == "normal-loss" }))

    let runtime = BattleRuntime(rules: fixture.rules)
    var state = makeState(for: testCase)
    state = runtime.submit(answerIndex: 0, to: state)
    state = runtime.advance(state)
    state = runtime.submit(answerIndex: 1, to: state)

    let retried = runtime.retry(state)

    #expect(retried.currentQuestionIndex == 0)
    #expect(retried.selectedAnswerIndex == nil)
    #expect(retried.lastAnswerWasCorrect == nil)
    #expect(retried.playerCurrentHP == testCase.playerStartingHP)
    #expect(retried.correctAnswers == 0)
    #expect(retried.wrongAnswers == 0)
    #expect(retried.xpGained == 0)
    #expect(retried.phase == .question)
    #expect(retried.won == nil)
}

private func loadFixture() throws -> BattleFixtureBundle {
    try BattleFixtureLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    ).load()
}

private func makeState(for testCase: BattleCasePayload) -> BattleState {
    BattleState(
        guest: BattleGuestSnapshot(
            id: "guest-\(testCase.guestName.lowercased().replacingOccurrences(of: " ", with: "-"))",
            displayName: testCase.guestName,
            isBoss: testCase.isBossBattle
        ),
        playerLevel: testCase.playerLevel,
        questions: testCase.questionResults.enumerated().map { index, result in
            BattleQuestionSnapshot.fixture(
                id: "q\(index + 1)",
                correctAnswerIndex: 0,
                isBonus: result.bonus
            )
        },
        playerStartingHP: testCase.playerStartingHP,
        playerCurrentHP: testCase.playerStartingHP,
        playerMaxHP: testCase.playerMaxHP
    )
}

private func runBattle(_ testCase: BattleCasePayload, runtime: BattleRuntime) -> BattleState {
    testCase.questionResults.reduce(makeState(for: testCase)) { state, result in
        let submitted = runtime.submit(answerIndex: result.correct ? 0 : 1, to: state)
        return runtime.advance(submitted)
    }
}
