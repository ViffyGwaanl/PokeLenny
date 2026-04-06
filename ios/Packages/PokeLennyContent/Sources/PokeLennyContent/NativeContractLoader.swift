import Foundation

public struct NativeContractLoader: Sendable {
    public var bundleRootURL: URL

    public init(bundleRootURL: URL) {
        self.bundleRootURL = bundleRootURL
    }

    public func load() throws -> NativeContractBundle {
        let decoder = JSONDecoder()
        let guestsEn = try decoder.decode(
            [GuestPayload].self,
            from: try Data(contentsOf: bundleRootURL.appendingPathComponent("content/guests.en.json"))
        )
        let guestsZh = try decoder.decode(
            [GuestPayload].self,
            from: try Data(contentsOf: bundleRootURL.appendingPathComponent("content/guests.zh.json"))
        )
        let stages = try decoder.decode(
            [StagePayload].self,
            from: try Data(contentsOf: bundleRootURL.appendingPathComponent("content/stages.json"))
        )
        let worlds = try decoder.decode(
            [WorldPayload].self,
            from: try Data(contentsOf: bundleRootURL.appendingPathComponent("content/worlds.json"))
        )

        return NativeContractBundle(
            guestsEn: guestsEn,
            guestsZh: guestsZh,
            stages: stages,
            worlds: worlds
        )
    }
}
