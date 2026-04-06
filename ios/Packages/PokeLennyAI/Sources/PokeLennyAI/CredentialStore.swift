public protocol CredentialStore: Sendable {
    func loadAPIKey(for provider: AIProvider) throws -> String?
    func saveAPIKey(_ apiKey: String, for provider: AIProvider) throws
}
