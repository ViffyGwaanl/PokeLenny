import SwiftUI
import PokeLennyAI

public struct AIConfigurationView: View {
    @Bindable private var store: AppStore
    @State private var selectedProvider: AIProvider
    @State private var baseURLString: String
    @State private var modelIdentifier: String
    @State private var apiKey: String
    @State private var statusMessage: String?

    public init(store: AppStore) {
        self.store = store
        let provider = store.preferredAIProvider
        let configuration = (try? store.aiConfiguration(for: provider)) ?? AIProviderConfiguration.default(for: provider)
        _selectedProvider = State(initialValue: provider)
        _baseURLString = State(initialValue: configuration.profile.baseURL.absoluteString)
        _modelIdentifier = State(initialValue: configuration.profile.modelIdentifier)
        _apiKey = State(initialValue: (try? store.apiKey(for: provider)) ?? "")
    }

    public var body: some View {
        Form {
            Section(title) {
                Picker(providerTitle, selection: $selectedProvider) {
                    ForEach(AIProvider.allCases, id: \.rawValue) { provider in
                        Text(label(for: provider)).tag(provider)
                    }
                }
                TextField(baseURLTitle, text: $baseURLString)
                    .disableAutomaticTextAssistance()
                    .autocorrectionDisabled()
                TextField(modelTitle, text: $modelIdentifier)
                    .disableAutomaticTextAssistance()
                    .autocorrectionDisabled()
                SecureField(apiKeyTitle, text: $apiKey)
            }

            if let statusMessage {
                Section {
                    Text(statusMessage)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Button(saveTitle) {
                    saveConfiguration()
                }
                Button(backTitle) {
                    store.openSettings()
                }
            }
        }
        .onAppear {
            loadProviderState(for: selectedProvider)
        }
        .onChange(of: selectedProvider) { _, newValue in
            loadProviderState(for: newValue)
        }
    }

    private var title: String {
        switch store.userSettings.preferences.language {
        case .english: "AI Configuration"
        case .simplifiedChinese: "AI 配置"
        }
    }

    private var providerTitle: String {
        switch store.userSettings.preferences.language {
        case .english: "Provider"
        case .simplifiedChinese: "供应商"
        }
    }

    private var baseURLTitle: String {
        switch store.userSettings.preferences.language {
        case .english: "Base URL"
        case .simplifiedChinese: "基础 URL"
        }
    }

    private var modelTitle: String {
        switch store.userSettings.preferences.language {
        case .english: "Model"
        case .simplifiedChinese: "模型"
        }
    }

    private var apiKeyTitle: String {
        switch store.userSettings.preferences.language {
        case .english: "API Key"
        case .simplifiedChinese: "API Key"
        }
    }

    private var saveTitle: String {
        switch store.userSettings.preferences.language {
        case .english: "Save Configuration"
        case .simplifiedChinese: "保存配置"
        }
    }

    private var backTitle: String {
        switch store.userSettings.preferences.language {
        case .english: "Back"
        case .simplifiedChinese: "返回"
        }
    }

    private func label(for provider: AIProvider) -> String {
        switch provider {
        case .openAI: "OpenAI"
        case .gemini: "Gemini"
        case .claude: "Claude"
        }
    }

    private func saveConfiguration() {
        do {
            try store.saveAIProviderConfiguration(
                provider: selectedProvider,
                baseURLString: baseURLString,
                modelIdentifier: modelIdentifier,
                apiKey: apiKey
            )
            statusMessage = store.userSettings.preferences.language == .english ? "Saved locally." : "已保存到本地。"
        } catch {
            statusMessage = store.userSettings.preferences.language == .english ? "Invalid configuration." : "配置无效。"
        }
    }

    private func loadProviderState(for provider: AIProvider) {
        let configuration = (try? store.aiConfiguration(for: provider)) ?? AIProviderConfiguration.default(for: provider)
        baseURLString = configuration.profile.baseURL.absoluteString
        modelIdentifier = configuration.profile.modelIdentifier
        apiKey = (try? store.apiKey(for: provider)) ?? ""
    }
}

private extension View {
    @ViewBuilder
    func disableAutomaticTextAssistance() -> some View {
#if os(iOS)
        textInputAutocapitalization(.never)
#else
        self
#endif
    }
}
