import Foundation
import PokeLennyDomain
import PokeLennyPersistence

public struct AppStrings: Sendable {
    public let language: AppLanguage

    public init(language: AppLanguage) {
        self.language = language
    }

    public var homeTitle: String {
        "PokeLenny"
    }

    public var homeSubtitle: String {
        switch language {
        case .english:
            "Native Apple build with local saves, bilingual content, and offline-first play."
        case .simplifiedChinese:
            "Apple 原生版本，支持本地存档、双语内容和离线优先游玩。"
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

    public var confirmNewGameTitle: String {
        switch language {
        case .english:
            "Start a fresh run?"
        case .simplifiedChinese:
            "确认开始新的进度？"
        }
    }

    public var confirmNewGameMessage: String {
        switch language {
        case .english:
            "This replaces the current in-memory run and updates autosave."
        case .simplifiedChinese:
            "这会替换当前进行中的进度，并更新自动存档。"
        }
    }

    public var confirmStartNewGame: String {
        switch language {
        case .english:
            "Start New Game"
        case .simplifiedChinese:
            "确认开始"
        }
    }

    public var cancel: String {
        switch language {
        case .english:
            "Cancel"
        case .simplifiedChinese:
            "取消"
        }
    }

    public var currentSession: String {
        switch language {
        case .english:
            "Current Session"
        case .simplifiedChinese:
            "当前进度"
        }
    }

    public var saveSlots: String {
        switch language {
        case .english:
            "Save Slots"
        case .simplifiedChinese:
            "存档槽"
        }
    }

    public var collection: String {
        switch language {
        case .english:
            "Collection"
        case .simplifiedChinese:
            "图鉴"
        }
    }

    public var settings: String {
        switch language {
        case .english:
            "Settings"
        case .simplifiedChinese:
            "设置"
        }
    }

    public var autosave: String {
        switch language {
        case .english:
            "Autosave"
        case .simplifiedChinese:
            "自动存档"
        }
    }

    public func manualSlotTitle(_ slot: SaveSlot) -> String {
        let suffix = slot.rawValue.uppercased()
        switch language {
        case .english:
            return "Manual \(suffix)"
        case .simplifiedChinese:
            return "手动 \(suffix)"
        }
    }

    public var back: String {
        switch language {
        case .english:
            "Back"
        case .simplifiedChinese:
            "返回"
        }
    }

    public var load: String {
        switch language {
        case .english:
            "Load"
        case .simplifiedChinese:
            "读取"
        }
    }

    public var save: String {
        switch language {
        case .english:
            "Save"
        case .simplifiedChinese:
            "保存"
        }
    }

    public var delete: String {
        switch language {
        case .english:
            "Delete"
        case .simplifiedChinese:
            "删除"
        }
    }

    public var emptySlot: String {
        switch language {
        case .english:
            "Empty"
        case .simplifiedChinese:
            "空槽位"
        }
    }

    public var manualSaveHint: String {
        switch language {
        case .english:
            "Start or continue a run before creating manual saves."
        case .simplifiedChinese:
            "先开始或继续一局，再创建手动存档。"
        }
    }

    public var stageLabel: String {
        switch language {
        case .english:
            "Stage"
        case .simplifiedChinese:
            "阶段"
        }
    }

    public var levelLabel: String {
        switch language {
        case .english:
            "Level"
        case .simplifiedChinese:
            "等级"
        }
    }

    public var capturedLabel: String {
        switch language {
        case .english:
            "Captured"
        case .simplifiedChinese:
            "已捕获"
        }
    }

    public var missingLabel: String {
        switch language {
        case .english:
            "Missing"
        case .simplifiedChinese:
            "未捕获"
        }
    }

    public var hpLabel: String {
        "HP"
    }

    public var xpLabel: String {
        "XP"
    }

    public var accuracyLabel: String {
        switch language {
        case .english:
            "Accuracy"
        case .simplifiedChinese:
            "正确率"
        }
    }

    public var questionLabel: String {
        switch language {
        case .english:
            "Question"
        case .simplifiedChinese:
            "题目"
        }
    }

    public var correctLabel: String {
        switch language {
        case .english:
            "Correct"
        case .simplifiedChinese:
            "正确"
        }
    }

    public var wrongLabel: String {
        switch language {
        case .english:
            "Wrong"
        case .simplifiedChinese:
            "错误"
        }
    }

    public var lastUpdatedLabel: String {
        switch language {
        case .english:
            "Updated"
        case .simplifiedChinese:
            "更新时间"
        }
    }

    public var unknownStage: String {
        switch language {
        case .english:
            "Stage TBD"
        case .simplifiedChinese:
            "阶段待定"
        }
    }

    public func stageValue(_ stage: Int?) -> String {
        guard let stage else {
            return unknownStage
        }

        switch language {
        case .english:
            return "Stage \(stage)"
        case .simplifiedChinese:
            return "阶段 \(stage)"
        }
    }

    public func questionCount(_ count: Int) -> String {
        switch language {
        case .english:
            return "\(count) questions"
        case .simplifiedChinese:
            return "\(count) 道题"
        }
    }

    public func collectionSummary(loadedCount: Int, capturedCount: Int) -> String {
        switch language {
        case .english:
            return "Loaded \(loadedCount) guests • Captured \(capturedCount)"
        case .simplifiedChinese:
            return "已加载 \(loadedCount) 位嘉宾 • 已捕获 \(capturedCount) 位"
        }
    }

    public func saveSlotSummary(stage: Int, level: Int, hp: Int, captured: Int) -> String {
        switch language {
        case .english:
            return "Stage \(stage) • Level \(level) • HP \(hp) • Captured \(captured)"
        case .simplifiedChinese:
            return "阶段 \(stage) • 等级 \(level) • HP \(hp) • 已捕获 \(captured)"
        }
    }

    public func lastUpdated(_ formattedDate: String) -> String {
        switch language {
        case .english:
            return "Updated \(formattedDate)"
        case .simplifiedChinese:
            return "更新于 \(formattedDate)"
        }
    }

    public var encounterPrompt: String {
        switch language {
        case .english:
            "Ready to prove your product knowledge?"
        case .simplifiedChinese:
            "准备好证明你的产品知识了吗？"
        }
    }

    public var startBattle: String {
        switch language {
        case .english:
            "Start Battle"
        case .simplifiedChinese:
            "开始战斗"
        }
    }

    public var openEpisode: String {
        switch language {
        case .english:
            "Open Episode"
        case .simplifiedChinese:
            "打开节目链接"
        }
    }

    public var backToMap: String {
        switch language {
        case .english:
            "Back To Map"
        case .simplifiedChinese:
            "返回地图"
        }
    }

    public var bonusQuestion: String {
        switch language {
        case .english:
            "Bonus Question"
        case .simplifiedChinese:
            "奖励题"
        }
    }

    public var answeredCorrectly: String {
        switch language {
        case .english:
            "Correct"
        case .simplifiedChinese:
            "回答正确"
        }
    }

    public var answeredIncorrectly: String {
        switch language {
        case .english:
            "Not quite"
        case .simplifiedChinese:
            "回答不正确"
        }
    }

    public var victory: String {
        switch language {
        case .english:
            "Victory"
        case .simplifiedChinese:
            "胜利"
        }
    }

    public var defeat: String {
        switch language {
        case .english:
            "Defeat"
        case .simplifiedChinese:
            "失败"
        }
    }

    public var perfectBattle: String {
        switch language {
        case .english:
            "Perfect Battle"
        case .simplifiedChinese:
            "完美战斗"
        }
    }

    public var retry: String {
        switch language {
        case .english:
            "Retry"
        case .simplifiedChinese:
            "重试"
        }
    }

    public var continueTitle: String {
        switch language {
        case .english:
            "Continue"
        case .simplifiedChinese:
            "继续"
        }
    }
}
