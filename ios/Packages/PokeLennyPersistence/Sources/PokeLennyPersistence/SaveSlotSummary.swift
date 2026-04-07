import Foundation
import PokeLennyDomain

public struct SaveSlotSummary: Equatable, Sendable {
    public var slot: SaveSlot
    public var playerName: String
    public var currentStage: Int
    public var playerLevel: Int
    public var playerCurrentHP: Int
    public var capturedGuestCount: Int
    public var lastModifiedAt: Date

    public init(
        slot: SaveSlot,
        playerName: String,
        currentStage: Int,
        playerLevel: Int,
        playerCurrentHP: Int,
        capturedGuestCount: Int,
        lastModifiedAt: Date
    ) {
        self.slot = slot
        self.playerName = playerName
        self.currentStage = currentStage
        self.playerLevel = playerLevel
        self.playerCurrentHP = playerCurrentHP
        self.capturedGuestCount = capturedGuestCount
        self.lastModifiedAt = lastModifiedAt
    }
}
