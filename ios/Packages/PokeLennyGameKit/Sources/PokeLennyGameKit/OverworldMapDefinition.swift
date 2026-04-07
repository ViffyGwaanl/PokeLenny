import PokeLennyDomain

public struct OverworldNPCDescriptor: Equatable, Sendable {
    public var id: String
    public var displayName: String
    public var tile: TilePosition

    public init(id: String, displayName: String, tile: TilePosition) {
        self.id = id
        self.displayName = displayName
        self.tile = tile
    }
}

public struct OverworldMapDefinition: Equatable, Sendable {
    public var id: String
    public var width: Int
    public var height: Int
    public var blockedTiles: Set<TilePosition>
    public var spawnTile: TilePosition
    public var encounterGuests: [OverworldNPCDescriptor]

    public init(
        id: String,
        width: Int,
        height: Int,
        blockedTiles: Set<TilePosition>,
        spawnTile: TilePosition,
        encounterGuests: [OverworldNPCDescriptor]
    ) {
        self.id = id
        self.width = width
        self.height = height
        self.blockedTiles = blockedTiles
        self.spawnTile = spawnTile
        self.encounterGuests = encounterGuests
    }

    public static func stageOnePrototype(encounterGuest: OverworldNPCDescriptor) -> OverworldMapDefinition {
        stageOnePrototype(encounterGuests: [encounterGuest])
    }

    public static func stageOnePrototype(encounterGuests: [OverworldNPCDescriptor]) -> OverworldMapDefinition {
        let borderTiles = Set((0..<14).flatMap { x in
            [
                TilePosition(x: x, y: 0),
                TilePosition(x: x, y: 9)
            ]
        })
        let sideTiles = Set((1..<9).flatMap { y in
            [
                TilePosition(x: 0, y: y),
                TilePosition(x: 13, y: y)
            ]
        })
        let interiorWall = Set((1..<9).map { TilePosition(x: 4, y: $0) })
        let spawnBlocker: Set<TilePosition> = [TilePosition(x: 6, y: 3)]

        return OverworldMapDefinition(
            id: "stage-one-prototype",
            width: 14,
            height: 10,
            blockedTiles: borderTiles
                .union(sideTiles)
                .union(interiorWall)
                .union(spawnBlocker),
            spawnTile: TilePosition(x: 6, y: 4),
            encounterGuests: encounterGuests
        )
    }
}
