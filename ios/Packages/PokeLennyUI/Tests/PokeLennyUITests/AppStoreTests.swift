import Foundation
import Testing
import PokeLennyContent
import PokeLennyDomain
@testable import PokeLennyUI

@MainActor
@Test func appStoreBootstrapsToHomeWithLoadedContract() throws {
    let bundle = NativeContractBundle(guestsEn: [], guestsZh: [], stages: [])
    let store = AppStore.preview(contractBundle: bundle)

    #expect(store.phase == .home)
    #expect(store.collectionGuestCount == 0)
}
