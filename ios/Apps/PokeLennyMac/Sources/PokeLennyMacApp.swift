import SwiftUI
import PokeLennyContent
import PokeLennyUI

@main
struct PokeLennyMacApp: App {
    @State private var store = AppStore.preview(
        contractBundle: NativeContractBundle(guestsEn: [], guestsZh: [], stages: [])
    )

    var body: some Scene {
        WindowGroup {
            RootShellView(store: store)
        }
        .defaultSize(width: 1280, height: 800)
    }
}
