import Foundation
import SwiftUI
import PokeLennyUI

@main
struct PokeLennyMacApp: App {
    @State private var store = AppStoreBootstrap.make()

    var body: some Scene {
        WindowGroup {
            RootShellView(store: store)
        }
        .defaultSize(width: 1280, height: 800)
    }
}
