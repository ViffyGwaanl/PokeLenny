import Foundation
import Testing
@testable import PokeLennyAI

@Test func providerProfileRejectsEmptyModel() throws {
    #expect(throws: ValidationError.self) {
        try AIProviderProfile(
            provider: .openAI,
            displayName: "OpenAI",
            baseURL: URL(string: "https://api.openai.com/v1")!,
            modelIdentifier: ""
        ).validated()
    }
}
