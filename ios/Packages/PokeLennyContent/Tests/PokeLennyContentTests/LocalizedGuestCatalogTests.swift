import Foundation
import Testing
@testable import PokeLennyContent

@Test func localizedGuestCatalogUsesChineseQuestionsWhenPreferredLocaleIsChinese() throws {
    let loader = NativeContractLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )
    let catalog = LocalizedGuestCatalog(bundle: try loader.load())

    let guest = try #require(catalog.guest(for: "guest-elena-verna", preferredLocaleIdentifier: "zh-Hans"))

    #expect(guest.locale == "zh")
    #expect(guest.questions.first?.prompt == "产品驱动销售与传统销售模式的核心区别是什么？")
}

@Test func localizedGuestCatalogFallsBackToEnglishWhenPreferredLocaleIsUnavailable() throws {
    let bundle = NativeContractBundle(
        guestsEn: [
            GuestPayload(
                id: "guest-fallback",
                displayName: "Fallback Guest",
                title: "Fallback Title",
                locale: "en",
                questions: [
                    GuestQuestionPayload(id: "q1", prompt: "English prompt", choices: ["A"], answer: "A", explanation: "E")
                ]
            )
        ],
        guestsZh: [],
        stages: [],
        worlds: []
    )
    let catalog = LocalizedGuestCatalog(bundle: bundle)

    let guest = try #require(catalog.guest(for: "guest-fallback", preferredLocaleIdentifier: "zh-Hans"))

    #expect(guest.locale == "en")
    #expect(guest.questions.first?.prompt == "English prompt")
}
