import Foundation
import Testing
import PokeLennyDomain
@testable import PokeLennyPersistence

@Test func userSettingsStoreRoundTripsAppPreferences() throws {
    let tempFile = URL(fileURLWithPath: NSTemporaryDirectory())
        .appendingPathComponent(UUID().uuidString)
        .appendingPathExtension("json")
    let store = UserSettingsStore(fileURL: tempFile)
    let settings = UserSettings(
        preferences: AppPreferences(
            language: .simplifiedChinese,
            prefersReducedMotion: true,
            aiHintsEnabled: false
        ),
        preferredAIProviderIdentifier: "gemini"
    )

    try store.save(settings)
    let loaded = try store.load()

    #expect(loaded == settings)
}
