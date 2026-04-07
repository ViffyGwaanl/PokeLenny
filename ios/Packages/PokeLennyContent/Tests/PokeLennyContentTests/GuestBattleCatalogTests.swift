import Foundation
import Testing
@testable import PokeLennyContent

@Test func guestBattleCatalogResolvesElenaProfileWithQuestions() throws {
    let loader = NativeContractLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )

    let bundle = try loader.load()
    let catalog = GuestBattleCatalog(bundle: bundle)
    let profile = try #require(catalog.profile(for: "guest-elena-verna"))

    #expect(profile.displayName == "Elena Verna")
    #expect(profile.questions.count == 5)
    #expect(profile.questions.allSatisfy { $0.choices.count == 4 })
}
