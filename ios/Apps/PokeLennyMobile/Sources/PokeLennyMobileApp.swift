import SwiftUI
import PokeLennyContent
import PokeLennyUI

@main
struct PokeLennyMobileApp: App {
    @State private var store = AppStore.preview(
        contractBundle: NativeContractBundle(guestsEn: [], guestsZh: [], stages: [])
    )

    var body: some Scene {
        WindowGroup {
            RootShellView(store: store)
        }
    }
}
