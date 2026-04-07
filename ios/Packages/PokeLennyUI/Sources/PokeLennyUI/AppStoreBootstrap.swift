import Foundation
import PokeLennyContent
import PokeLennyPersistence

public enum AppStoreBootstrap {
    @MainActor
    public static func make(resourceRootURL: URL, savesDirectory: URL, settingsFileURL: URL) -> AppStore {
        let bundle = (try? NativeContractLoader(bundleRootURL: resourceRootURL).load()) ?? .empty
        let battleFixture = (try? BattleFixtureLoader(bundleRootURL: resourceRootURL).load()) ?? AppStore.defaultBattleFixture
        let store = AppStore(
            contractBundle: bundle,
            battleFixture: battleFixture,
            sessionStore: FileSessionStore(rootDirectory: savesDirectory),
            settingsStore: UserSettingsStore(fileURL: settingsFileURL)
        )
        try? store.bootstrap()
        return store
    }

    @MainActor
    public static func make(bundle: Bundle = .main, fileManager: FileManager = .default) -> AppStore {
        make(
            resourceRootURL: bundle.resourceURL ?? fileManager.temporaryDirectory,
            savesDirectory: defaultSavesDirectory(bundle: bundle, fileManager: fileManager),
            settingsFileURL: defaultSettingsFileURL(bundle: bundle, fileManager: fileManager)
        )
    }

    public static func defaultSavesDirectory(
        bundle: Bundle = .main,
        fileManager: FileManager = .default
    ) -> URL {
        let baseURL = (try? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? fileManager.temporaryDirectory

        return baseURL
            .appendingPathComponent(bundle.bundleIdentifier ?? "PokeLenny", isDirectory: true)
            .appendingPathComponent("Saves", isDirectory: true)
    }

    public static func defaultSettingsFileURL(
        bundle: Bundle = .main,
        fileManager: FileManager = .default
    ) -> URL {
        let baseURL = (try? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? fileManager.temporaryDirectory

        return baseURL
            .appendingPathComponent(bundle.bundleIdentifier ?? "PokeLenny", isDirectory: true)
            .appendingPathComponent("Settings", isDirectory: true)
            .appendingPathComponent("user-settings.json")
    }
}
