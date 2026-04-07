import Foundation

public enum AppLanguage: String, Codable, CaseIterable, Sendable {
    case english = "en"
    case simplifiedChinese = "zh-Hans"

    public init(localeIdentifier: String) {
        if localeIdentifier.lowercased().hasPrefix("zh") {
            self = .simplifiedChinese
        } else {
            self = .english
        }
    }
}

public struct AppPreferences: Codable, Equatable, Sendable {
    public var language: AppLanguage
    public var prefersReducedMotion: Bool
    public var aiHintsEnabled: Bool

    public init(
        language: AppLanguage = AppLanguage(localeIdentifier: Locale.current.identifier),
        prefersReducedMotion: Bool = false,
        aiHintsEnabled: Bool = true
    ) {
        self.language = language
        self.prefersReducedMotion = prefersReducedMotion
        self.aiHintsEnabled = aiHintsEnabled
    }
}
