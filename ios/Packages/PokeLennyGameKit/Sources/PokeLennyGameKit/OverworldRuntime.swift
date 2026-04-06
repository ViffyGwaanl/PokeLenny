import PokeLennyDomain

public enum OverworldMoveDirection: Sendable {
    case up
    case down
    case left
    case right
}

public enum OverworldRuntimeEvent: Equatable, Sendable {
    case blocked
    case moved(OverworldState)
    case encounter(guestID: String, state: OverworldState)
}

public struct OverworldRuntime: Sendable {
    public let map: OverworldMapDefinition
    public private(set) var state: OverworldState

    public init(map: OverworldMapDefinition, state: OverworldState) {
        self.map = map
        self.state = state
    }

    public mutating func move(_ direction: OverworldMoveDirection) -> OverworldRuntimeEvent {
        let candidate = nextTile(from: state.playerTile, direction: direction)
        guard isWalkable(candidate) else {
            return .blocked
        }

        state.playerTile = candidate
        state.facing = facing(for: direction)

        if let guest = map.encounterGuests.first(where: { manhattan($0.tile, candidate) <= 1 }) {
            return .encounter(guestID: guest.id, state: state)
        }

        return .moved(state)
    }

    private func nextTile(from tile: TilePosition, direction: OverworldMoveDirection) -> TilePosition {
        switch direction {
        case .up:
            return TilePosition(x: tile.x, y: tile.y - 1)
        case .down:
            return TilePosition(x: tile.x, y: tile.y + 1)
        case .left:
            return TilePosition(x: tile.x - 1, y: tile.y)
        case .right:
            return TilePosition(x: tile.x + 1, y: tile.y)
        }
    }

    private func facing(for direction: OverworldMoveDirection) -> FacingDirection {
        switch direction {
        case .up:
            return .up
        case .down:
            return .down
        case .left:
            return .left
        case .right:
            return .right
        }
    }

    private func isWalkable(_ tile: TilePosition) -> Bool {
        guard tile.x >= 0, tile.y >= 0, tile.x < map.width, tile.y < map.height else {
            return false
        }

        return !map.blockedTiles.contains(tile)
    }

    private func manhattan(_ lhs: TilePosition, _ rhs: TilePosition) -> Int {
        abs(lhs.x - rhs.x) + abs(lhs.y - rhs.y)
    }
}
