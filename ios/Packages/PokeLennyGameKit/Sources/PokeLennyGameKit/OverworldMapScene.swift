import SpriteKit
import PokeLennyDomain

public final class OverworldMapScene: SKScene {
    private let tileSize: CGFloat = 32
    private var runtime: OverworldRuntime
    private let onStateChange: (OverworldState) -> Void
    private let onEncounter: (String) -> Void
    private let playerNode = SKShapeNode(rectOf: CGSize(width: 24, height: 24), cornerRadius: 8)

    public init(
        map: OverworldMapDefinition,
        state: OverworldState,
        onStateChange: @escaping (OverworldState) -> Void,
        onEncounter: @escaping (String) -> Void
    ) {
        self.runtime = OverworldRuntime(map: map, state: state)
        self.onStateChange = onStateChange
        self.onEncounter = onEncounter
        super.init(size: CGSize(width: map.width * 32, height: map.height * 32))
        scaleMode = .resizeFill
        backgroundColor = .black
        buildScene()
        render(runtime.state)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    public func move(_ direction: OverworldMoveDirection) {
        switch runtime.move(direction) {
        case .blocked:
            playerNode.run(
                .sequence([
                    .scale(to: 1.08, duration: 0.06),
                    .scale(to: 1.0, duration: 0.06)
                ])
            )
        case .moved(let state):
            render(state)
            onStateChange(state)
        case .encounter(let guestID, let state):
            render(state)
            onStateChange(state)
            onEncounter(guestID)
        }
    }

    private func buildScene() {
        for y in 0..<runtime.map.height {
            for x in 0..<runtime.map.width {
                let tilePosition = TilePosition(x: x, y: y)
                let tile = SKShapeNode(rectOf: CGSize(width: 30, height: 30), cornerRadius: 5)
                tile.position = point(for: tilePosition)
                tile.strokeColor = .clear
                tile.fillColor = runtime.map.blockedTiles.contains(tilePosition)
                    ? SKColor(white: 0.2, alpha: 1)
                    : SKColor(red: 0.27, green: 0.54, blue: 0.35, alpha: 1)
                addChild(tile)
            }
        }

        playerNode.fillColor = SKColor(red: 0.19, green: 0.44, blue: 0.82, alpha: 1)
        playerNode.strokeColor = .clear
        addChild(playerNode)

        for guest in runtime.map.encounterGuests {
            let node = SKShapeNode(circleOfRadius: 11)
            node.fillColor = SKColor(red: 0.95, green: 0.54, blue: 0.13, alpha: 1)
            node.strokeColor = .clear
            node.position = point(for: guest.tile)
            addChild(node)
        }
    }

    private func render(_ state: OverworldState) {
        playerNode.position = point(for: state.playerTile)
    }

    private func point(for tile: TilePosition) -> CGPoint {
        CGPoint(
            x: CGFloat(tile.x) * tileSize + tileSize / 2,
            y: CGFloat(runtime.map.height - tile.y - 1) * tileSize + tileSize / 2
        )
    }
}
