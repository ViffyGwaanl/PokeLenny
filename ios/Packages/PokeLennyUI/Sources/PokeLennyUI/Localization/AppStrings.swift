import PokeLennyDomain

public struct AppStrings: Sendable {
    public let language: AppLanguage

    public init(language: AppLanguage) {
        self.language = language
    }

    public var homeTitle: String {
        switch language {
        case .english:
            "PokeLenny"
        case .simplifiedChinese:
            "PokeLenny"
        }
    }

    public var continueGame: String {
        switch language {
        case .english:
            "Continue Game"
        case .simplifiedChinese:
            "继续游戏"
        }
    }

    public var newGame: String {
        switch language {
        case .english:
            "New Game"
        case .simplifiedChinese:
            "开始新游戏"
        }
    }
}
