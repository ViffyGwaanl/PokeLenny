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
}
