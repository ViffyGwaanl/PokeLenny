import SwiftUI
import SpriteKit
import PokeLennyDomain

public struct OverworldView: View {
    @State private var scene: OverworldMapScene
    private let map: OverworldMapDefinition

    public init(
        map: OverworldMapDefinition,
        state: OverworldState,
        onStateChange: @escaping (OverworldState) -> Void,
        onEncounter: @escaping (String) -> Void
    ) {
        self.map = map
        _scene = State(
            initialValue: OverworldMapScene(
                map: map,
                state: state,
                onStateChange: onStateChange,
                onEncounter: onEncounter
            )
        )
    }

    public var body: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Map Exploration")
                    .font(.title2.bold())
                Text("Move to Elena to trigger the encounter.")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            SpriteView(scene: scene)
                .aspectRatio(CGFloat(map.width) / CGFloat(map.height), contentMode: .fit)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))

            DirectionPad(
                moveLeft: { scene.move(.left) },
                moveUp: { scene.move(.up) },
                moveDown: { scene.move(.down) },
                moveRight: { scene.move(.right) }
            )
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

private struct DirectionPad: View {
    let moveLeft: () -> Void
    let moveUp: () -> Void
    let moveDown: () -> Void
    let moveRight: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            ControlButton(title: "Up", action: moveUp)
            HStack(spacing: 10) {
                ControlButton(title: "Left", action: moveLeft)
                ControlButton(title: "Down", action: moveDown)
                ControlButton(title: "Right", action: moveRight)
            }
        }
    }
}

private struct ControlButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .frame(minWidth: 88)
    }
}
