import Foundation
import PokeLennyDomain

public struct UserSettings: Codable, Equatable, Sendable {
    public var preferences: AppPreferences
    public var preferredAIProviderIdentifier: String?

    public init(
        preferences: AppPreferences = AppPreferences(),
        preferredAIProviderIdentifier: String? = nil
    ) {
        self.preferences = preferences
        self.preferredAIProviderIdentifier = preferredAIProviderIdentifier
    }

    enum CodingKeys: String, CodingKey {
        case preferences
        case preferredAIProviderIdentifier
        case preferredLocaleIdentifier
        case prefersReducedMotion
        case aiHintsEnabled
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let preferences = try container.decodeIfPresent(AppPreferences.self, forKey: .preferences) {
            self.preferences = preferences
        } else {
            let localeIdentifier = try container.decodeIfPresent(String.self, forKey: .preferredLocaleIdentifier)
                ?? Locale.current.identifier
            let prefersReducedMotion = try container.decodeIfPresent(Bool.self, forKey: .prefersReducedMotion) ?? false
            let aiHintsEnabled = try container.decodeIfPresent(Bool.self, forKey: .aiHintsEnabled) ?? true
            self.preferences = AppPreferences(
                language: AppLanguage(localeIdentifier: localeIdentifier),
                prefersReducedMotion: prefersReducedMotion,
                aiHintsEnabled: aiHintsEnabled
            )
        }

        preferredAIProviderIdentifier = try container.decodeIfPresent(
            String.self,
            forKey: .preferredAIProviderIdentifier
        )
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(preferences, forKey: .preferences)
        try container.encodeIfPresent(preferredAIProviderIdentifier, forKey: .preferredAIProviderIdentifier)
    }
}

public struct UserSettingsStore: Sendable {
    public var fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load() throws -> UserSettings {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return UserSettings()
        }

        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode(UserSettings.self, from: data)
    }

    public func save(_ settings: UserSettings) throws {
        let directoryURL = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(settings)
        try data.write(to: fileURL, options: .atomic)
    }
}
