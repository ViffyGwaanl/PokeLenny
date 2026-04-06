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
            from: try data(for: "content/guests.en.json")
        )
        let guestsZh = try decoder.decode(
            [GuestPayload].self,
            from: try data(for: "content/guests.zh.json")
        )
        let stages = try decoder.decode(
            [StagePayload].self,
            from: try data(for: "content/stages.json")
        )
        let worlds = try decoder.decode(
            [WorldPayload].self,
            from: try data(for: "content/worlds.json")
        )

        return NativeContractBundle(
            guestsEn: guestsEn,
            guestsZh: guestsZh,
            stages: stages,
            worlds: worlds
        )
    }

    private func data(for relativePath: String) throws -> Data {
        let nestedURL = bundleRootURL.appendingPathComponent(relativePath)
        if FileManager.default.fileExists(atPath: nestedURL.path) {
            return try Data(contentsOf: nestedURL)
        }

        // Xcode app bundles flatten copied folder contents into the resources root.
        let flattenedURL = bundleRootURL.appendingPathComponent((relativePath as NSString).lastPathComponent)
        return try Data(contentsOf: flattenedURL)
    }
}
