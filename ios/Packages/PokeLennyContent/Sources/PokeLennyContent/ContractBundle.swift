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
    public let title: String?
    public let avatarPath: String?
    public let stage: Int?
    public let episodeURL: String?
    public let episodeTitle: String?
    public let locale: String?
    public let questions: [GuestQuestionPayload]

    public init(
        id: String,
        displayName: String,
        title: String? = nil,
        avatarPath: String? = nil,
        stage: Int? = nil,
        episodeURL: String? = nil,
        episodeTitle: String? = nil,
        locale: String? = nil,
        questions: [GuestQuestionPayload] = []
    ) {
        self.id = id
        self.displayName = displayName
        self.title = title
        self.avatarPath = avatarPath
        self.stage = stage
        self.episodeURL = episodeURL
        self.episodeTitle = episodeTitle
        self.locale = locale
        self.questions = questions
    }

    enum CodingKeys: String, CodingKey {
        case id
        case displayName
        case title
        case avatarPath
        case stage
        case episodeURL
        case episodeTitle
        case locale
        case questions
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        displayName = try container.decode(String.self, forKey: .displayName)
        title = try container.decodeIfPresent(String.self, forKey: .title)
        avatarPath = try container.decodeIfPresent(String.self, forKey: .avatarPath)
        stage = try container.decodeIfPresent(Int.self, forKey: .stage)
        episodeURL = try container.decodeIfPresent(String.self, forKey: .episodeURL)
        episodeTitle = try container.decodeIfPresent(String.self, forKey: .episodeTitle)
        locale = try container.decodeIfPresent(String.self, forKey: .locale)
        questions = try container.decodeIfPresent([GuestQuestionPayload].self, forKey: .questions) ?? []
    }
}

public struct GuestQuestionPayload: Codable, Equatable, Sendable {
    public let id: String
    public let prompt: String
    public let choices: [String]
    public let answer: String
    public let explanation: String
    public let difficulty: String?
    public let difficultyRaw: String?

    public init(
        id: String,
        prompt: String = "",
        choices: [String] = [],
        answer: String = "",
        explanation: String = "",
        difficulty: String? = nil,
        difficultyRaw: String? = nil
    ) {
        self.id = id
        self.prompt = prompt
        self.choices = choices
        self.answer = answer
        self.explanation = explanation
        self.difficulty = difficulty
        self.difficultyRaw = difficultyRaw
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
