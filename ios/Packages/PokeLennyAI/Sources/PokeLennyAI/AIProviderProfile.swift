import Foundation

public enum AIProvider: String, Codable, CaseIterable, Sendable {
    case openAI
    case gemini
    case claude
}

public enum ValidationError: Error, Equatable, Sendable {
    case emptyModel
}

public struct AIProviderProfile: Codable, Equatable, Sendable {
    public var provider: AIProvider
    public var displayName: String
    public var baseURL: URL
    public var modelIdentifier: String

    public init(provider: AIProvider, displayName: String, baseURL: URL, modelIdentifier: String) {
        self.provider = provider
        self.displayName = displayName
        self.baseURL = baseURL
        self.modelIdentifier = modelIdentifier
    }

    public func validated() throws -> AIProviderProfile {
        guard !modelIdentifier.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ValidationError.emptyModel
        }

        return self
    }

    public static func defaultProfile(for provider: AIProvider) -> AIProviderProfile {
        switch provider {
        case .openAI:
            AIProviderProfile(
                provider: .openAI,
                displayName: "OpenAI",
                baseURL: URL(string: "https://api.openai.com/v1")!,
                modelIdentifier: "gpt-4.1-mini"
            )
        case .gemini:
            AIProviderProfile(
                provider: .gemini,
                displayName: "Gemini",
                baseURL: URL(string: "https://generativelanguage.googleapis.com/v1beta")!,
                modelIdentifier: "gemini-2.5-flash"
            )
        case .claude:
            AIProviderProfile(
                provider: .claude,
                displayName: "Claude",
                baseURL: URL(string: "https://api.anthropic.com/v1")!,
                modelIdentifier: "claude-3-7-sonnet-latest"
            )
        }
    }
}
