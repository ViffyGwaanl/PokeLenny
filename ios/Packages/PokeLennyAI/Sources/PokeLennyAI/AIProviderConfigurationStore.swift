import Foundation

public struct AIProviderConfigurationStore: Sendable {
    public var fileURL: URL
    public var credentialStore: any CredentialStore

    public init(
        fileURL: URL,
        credentialStore: any CredentialStore = KeychainCredentialStore()
    ) {
        self.fileURL = fileURL
        self.credentialStore = credentialStore
    }

    public func loadConfiguration(for provider: AIProvider) throws -> AIProviderConfiguration {
        let configurations = (try? loadConfigurations()) ?? [:]
        return configurations[provider.rawValue] ?? .default(for: provider)
    }

    public func loadAPIKey(for provider: AIProvider) throws -> String? {
        try credentialStore.loadAPIKey(for: provider)
    }

    public func saveConfiguration(_ configuration: AIProviderConfiguration, apiKey: String?) throws {
        let validated = try configuration.validated()
        var configurations = (try? loadConfigurations()) ?? [:]
        configurations[validated.profile.provider.rawValue] = validated
        try persist(configurations)

        let trimmedAPIKey = apiKey?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if trimmedAPIKey.isEmpty {
            try credentialStore.deleteAPIKey(for: validated.profile.provider)
        } else {
            try credentialStore.saveAPIKey(trimmedAPIKey, for: validated.profile.provider)
        }
    }

    private func loadConfigurations() throws -> [String: AIProviderConfiguration] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return [:]
        }

        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode([String: AIProviderConfiguration].self, from: data)
    }

    private func persist(_ configurations: [String: AIProviderConfiguration]) throws {
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let data = try JSONEncoder().encode(configurations)
        try data.write(to: fileURL, options: .atomic)
    }
}
