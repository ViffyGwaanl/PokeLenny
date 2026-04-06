public struct NativeContractBundle: Sendable {
    public let guestsEn: [GuestPayload]
    public let guestsZh: [GuestPayload]
    public let stages: [StagePayload]
    public let worlds: [WorldPayload]

    public init(
        guestsEn: [GuestPayload],
        guestsZh: [GuestPayload],
        stages: [StagePayload],
        worlds: [WorldPayload]
    ) {
        self.guestsEn = guestsEn
        self.guestsZh = guestsZh
        self.stages = stages
        self.worlds = worlds
    }

    public static let empty = NativeContractBundle(
        guestsEn: [],
        guestsZh: [],
        stages: [],
        worlds: []
    )
}

public struct GuestPayload: Codable, Equatable, Sendable {
    public let id: String
    public let displayName: String
    public let stage: Int?

    public init(id: String, displayName: String, stage: Int?) {
        self.id = id
        self.displayName = displayName
        self.stage = stage
    }
}

public struct StagePayload: Codable, Equatable, Sendable {
    public let stage: Int
    public let guestIDs: [String]

    public init(stage: Int, guestIDs: [String]) {
        self.stage = stage
        self.guestIDs = guestIDs
    }
}

public struct WorldPayload: Codable, Equatable, Sendable {
    public let worldIndex: Int
    public let key: String
    public let tilesetName: String
    public let tilesKey: String
    public let segmentWidth: Int?
    public let spawnableTileIDs: [Int]
    public let music: String
    public let layers: WorldLayerPayload

    public init(
        worldIndex: Int,
        key: String,
        tilesetName: String,
        tilesKey: String,
        segmentWidth: Int?,
        spawnableTileIDs: [Int],
        music: String,
        layers: WorldLayerPayload
    ) {
        self.worldIndex = worldIndex
        self.key = key
        self.tilesetName = tilesetName
        self.tilesKey = tilesKey
        self.segmentWidth = segmentWidth
        self.spawnableTileIDs = spawnableTileIDs
        self.music = music
        self.layers = layers
    }
}

public struct WorldLayerPayload: Codable, Equatable, Sendable {
    public let below: String?
    public let world: String
    public let above: String?
    public let objects: String?

    public init(below: String?, world: String, above: String?, objects: String? = nil) {
        self.below = below
        self.world = world
        self.above = above
        self.objects = objects
    }
}
