public struct NativeContractBundle: Sendable {
    public let guestsEn: [GuestPayload]
    public let guestsZh: [GuestPayload]
    public let stages: [StagePayload]

    public init(guestsEn: [GuestPayload], guestsZh: [GuestPayload], stages: [StagePayload]) {
        self.guestsEn = guestsEn
        self.guestsZh = guestsZh
        self.stages = stages
    }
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
