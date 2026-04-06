import SwiftUI

public struct OverworldPlaceholderView: View {
    public init() {}

    public var body: some View {
        VStack(spacing: 12) {
            Text("Overworld")
                .font(.largeTitle.bold())
            Text("SpriteKit vertical slice lands in Subproject 4.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }
}
