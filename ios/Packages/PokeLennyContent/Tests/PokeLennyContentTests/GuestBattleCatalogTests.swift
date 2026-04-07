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

@Test func guestBattleCatalogUsesLocalizedQuestionSetWhenRequested() throws {
    let loader = NativeContractLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )

    let bundle = try loader.load()
    let catalog = GuestBattleCatalog(bundle: bundle)
    let profile = try #require(catalog.profile(for: "guest-elena-verna", preferredLocaleIdentifier: "zh-Hans"))

    #expect(profile.locale == "zh")
    #expect(profile.questions.first?.prompt == "产品驱动销售与传统销售模式的核心区别是什么？")
}
