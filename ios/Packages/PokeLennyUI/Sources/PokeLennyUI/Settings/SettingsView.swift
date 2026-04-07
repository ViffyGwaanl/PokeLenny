import SwiftUI
import PokeLennyDomain

public struct SettingsView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        Form {
            Section(title) {
                Picker(languageTitle, selection: languageBinding) {
                    Text("English").tag(AppLanguage.english)
                    Text("简体中文").tag(AppLanguage.simplifiedChinese)
                }

                Toggle(reducedMotionTitle, isOn: reducedMotionBinding)
                Toggle(aiHintsTitle, isOn: aiHintsBinding)
            }

            Section {
                Button(aiConfigurationTitle) {
                    store.openAIConfiguration()
                }
                Button(backTitle) {
                    store.returnHome()
                }
            }
        }
    }

    private var title: String {
        switch store.userSettings.preferences.language {
        case .english: "Settings"
        case .simplifiedChinese: "设置"
        }
    }

    private var languageTitle: String {
        switch store.userSettings.preferences.language {
        case .english: "Language"
        case .simplifiedChinese: "语言"
        }
    }

    private var reducedMotionTitle: String {
        switch store.userSettings.preferences.language {
        case .english: "Reduced Motion"
        case .simplifiedChinese: "减少动效"
        }
    }

    private var aiHintsTitle: String {
        switch store.userSettings.preferences.language {
        case .english: "AI Hints"
        case .simplifiedChinese: "AI 提示"
        }
    }

    private var aiConfigurationTitle: String {
        switch store.userSettings.preferences.language {
        case .english: "AI Configuration"
        case .simplifiedChinese: "AI 配置"
        }
    }

    private var backTitle: String {
        switch store.userSettings.preferences.language {
        case .english: "Back"
        case .simplifiedChinese: "返回"
        }
    }

    private var languageBinding: Binding<AppLanguage> {
        Binding(
            get: { store.userSettings.preferences.language },
            set: { newValue in
                var preferences = store.userSettings.preferences
                preferences.language = newValue
                store.updatePreferences(preferences)
            }
        )
    }

    private var reducedMotionBinding: Binding<Bool> {
        Binding(
            get: { store.userSettings.preferences.prefersReducedMotion },
            set: { newValue in
                var preferences = store.userSettings.preferences
                preferences.prefersReducedMotion = newValue
                store.updatePreferences(preferences)
            }
        )
    }

    private var aiHintsBinding: Binding<Bool> {
        Binding(
            get: { store.userSettings.preferences.aiHintsEnabled },
            set: { newValue in
                var preferences = store.userSettings.preferences
                preferences.aiHintsEnabled = newValue
                store.updatePreferences(preferences)
            }
        )
    }
}
