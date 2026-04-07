import Foundation
import Testing
@testable import PokeLennyContent

@Test func battleFixtureLoaderDecodesRulesAndCases() throws {
    let loader = BattleFixtureLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )

    let fixture = try loader.load()

    #expect(fixture.rules.defaultQuestionCount == 3)
    #expect(fixture.rules.winThreshold.minimumAccuracy == 0.6)
    #expect(fixture.rules.rewards.bossCorrectXPOverride == 30)
    #expect(fixture.cases.count == 5)
}
