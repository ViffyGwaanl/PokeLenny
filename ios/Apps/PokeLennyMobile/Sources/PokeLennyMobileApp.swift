import Foundation
import SwiftUI
import PokeLennyUI

@main
struct PokeLennyMobileApp: App {
    @State private var store = AppStoreBootstrap.make()

    var body: some Scene {
        WindowGroup {
            RootShellView(store: store)
        }
    }
}
