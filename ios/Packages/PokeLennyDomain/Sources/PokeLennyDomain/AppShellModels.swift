public struct PlayerState: Codable, Equatable, Sendable {
    public var level: Int
    public var xp: Int
    public var hp: Int
    public var maxHP: Int

    public init(level: Int, xp: Int, hp: Int, maxHP: Int) {
        self.level = level
        self.xp = xp
        self.hp = hp
        self.maxHP = maxHP
    }
}

public struct CollectionState: Codable, Equatable, Sendable {
    public var capturedGuestIDs: Set<String>

    public init(capturedGuestIDs: Set<String> = []) {
        self.capturedGuestIDs = capturedGuestIDs
    }

    public mutating func capture(guestID: String) {
        capturedGuestIDs.insert(guestID)
    }
}
