import Foundation
import Testing
@testable import PokeLennyAI

@Test func providerConfigurationBuildsDefaultProfilesForAllSupportedProviders() throws {
    let openAI = AIProviderConfiguration.default(for: .openAI)
    let gemini = AIProviderConfiguration.default(for: .gemini)
    let claude = AIProviderConfiguration.default(for: .claude)

    #expect(openAI.profile.baseURL == URL(string: "https://api.openai.com/v1")!)
    #expect(gemini.profile.baseURL == URL(string: "https://generativelanguage.googleapis.com/v1beta")!)
    #expect(claude.profile.baseURL == URL(string: "https://api.anthropic.com/v1")!)
}

@Test func providerConfigurationValidationRejectsEmptyModels() throws {
    let configuration = AIProviderConfiguration(
        profile: AIProviderProfile(
            provider: .openAI,
            displayName: "OpenAI",
            baseURL: URL(string: "https://api.openai.com/v1")!,
            modelIdentifier: ""
        ),
        requestPolicy: AIRequestPolicy(),
        isEnabled: true
    )

    #expect(throws: ValidationError.self) {
        try configuration.validated()
    }
}
