import Foundation
import Testing
@testable import PokeLennyContent

@Test func contractLoaderDecodesExportedGuestStageAndWorldCounts() throws {
    let loader = NativeContractLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )

    let bundle = try loader.load()

    #expect(bundle.guestsEn.count == 280)
    #expect(bundle.guestsZh.count == 280)
    #expect(bundle.stages.count == 28)
    #expect(bundle.worlds.count == 2)
    #expect(bundle.worlds.first?.key == "large-map")
}
