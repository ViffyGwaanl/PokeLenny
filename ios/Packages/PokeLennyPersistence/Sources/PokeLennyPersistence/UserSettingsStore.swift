import Foundation

public struct UserSettings: Codable, Equatable, Sendable {
    public var preferredLocaleIdentifier: String
    public var prefersReducedMotion: Bool
    public var aiHintsEnabled: Bool

    public init(
        preferredLocaleIdentifier: String = Locale.current.identifier,
        prefersReducedMotion: Bool = false,
        aiHintsEnabled: Bool = true
    ) {
        self.preferredLocaleIdentifier = preferredLocaleIdentifier
        self.prefersReducedMotion = prefersReducedMotion
        self.aiHintsEnabled = aiHintsEnabled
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
