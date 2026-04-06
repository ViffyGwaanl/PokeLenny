import Foundation
import Testing
@testable import PokeLennyContent

@Test func stageEncounterCatalogResolvesStageOneEncounterGuests() throws {
    let loader = NativeContractLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )

    let bundle = try loader.load()
    let catalog = StageEncounterCatalog(bundle: bundle)
    let guests = catalog.guests(for: 1)

    #expect(guests.count == 10)
    #expect(guests.contains(where: { $0.id == "guest-elena-verna" }))
}
