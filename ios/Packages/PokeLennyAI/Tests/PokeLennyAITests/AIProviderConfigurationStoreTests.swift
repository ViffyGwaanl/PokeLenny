import Foundation
import Testing
@testable import PokeLennyAI

@Test func configurationStoreReturnsDefaultConfigurationWhenNoOverrideExists() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let credentials = InMemoryCredentialStore()
    let store = AIProviderConfigurationStore(
        fileURL: tempRoot.appendingPathComponent("ai-provider-configurations.json"),
        credentialStore: credentials
    )

    let configuration = try store.loadConfiguration(for: .gemini)

    #expect(configuration == .default(for: .gemini))
    #expect(try store.loadAPIKey(for: .gemini) == nil)
}

@Test func configurationStorePersistsConfigurationAndAPIKey() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let credentials = InMemoryCredentialStore()
    let store = AIProviderConfigurationStore(
        fileURL: tempRoot.appendingPathComponent("ai-provider-configurations.json"),
        credentialStore: credentials
    )
    let configuration = AIProviderConfiguration(
        profile: AIProviderProfile(
            provider: .claude,
            displayName: "Claude",
            baseURL: URL(string: "https://example.com/v1")!,
            modelIdentifier: "claude-custom"
        ),
        requestPolicy: AIRequestPolicy(timeoutInterval: 30, allowsFallbackResponses: false),
        isEnabled: true
    )

    try store.saveConfiguration(configuration, apiKey: "secret-key")

    #expect(try store.loadConfiguration(for: .claude) == configuration)
    #expect(try store.loadAPIKey(for: .claude) == "secret-key")
}

@Test func configurationStoreClearsAPIKeyWhenSavedWithoutCredential() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let credentials = InMemoryCredentialStore()
    let store = AIProviderConfigurationStore(
        fileURL: tempRoot.appendingPathComponent("ai-provider-configurations.json"),
        credentialStore: credentials
    )
    let configuration = AIProviderConfiguration.default(for: .openAI)

    try store.saveConfiguration(configuration, apiKey: "secret-key")
    try store.saveConfiguration(configuration, apiKey: "")

    #expect(try store.loadAPIKey(for: .openAI) == nil)
}

private final class InMemoryCredentialStore: CredentialStore, @unchecked Sendable {
    private var keys: [AIProvider: String] = [:]

    func loadAPIKey(for provider: AIProvider) throws -> String? {
        keys[provider]
    }

    func saveAPIKey(_ apiKey: String, for provider: AIProvider) throws {
        keys[provider] = apiKey
    }

    func deleteAPIKey(for provider: AIProvider) throws {
        keys[provider] = nil
    }
}
