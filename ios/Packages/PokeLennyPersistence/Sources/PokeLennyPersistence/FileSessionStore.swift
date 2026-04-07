import Foundation
import PokeLennyDomain

public enum SaveSlot: String, CaseIterable, Codable, Sendable {
    case autosave
    case slot1
    case slot2
    case slot3
}

public struct FileSessionStore: Sendable {
    public var rootDirectory: URL

    public init(rootDirectory: URL) {
        self.rootDirectory = rootDirectory
    }

    public func save(_ snapshot: SessionSnapshot, to slot: SaveSlot) throws {
        try FileManager.default.createDirectory(at: rootDirectory, withIntermediateDirectories: true)
        let fileURL = fileURL(for: slot)
        let data = try JSONEncoder().encode(snapshot)
        try data.write(to: fileURL, options: .atomic)
    }

    public func load(from slot: SaveSlot) throws -> SessionSnapshot {
        let data = try Data(contentsOf: fileURL(for: slot))
        return try JSONDecoder().decode(SessionSnapshot.self, from: data)
    }

    public func summary(for slot: SaveSlot) throws -> SaveSlotSummary? {
        let fileURL = fileURL(for: slot)
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }

        let snapshot = try load(from: slot)
        let attributes = try FileManager.default.attributesOfItem(atPath: fileURL.path)
        let lastModifiedAt = attributes[.modificationDate] as? Date ?? .distantPast

        return SaveSlotSummary(
            slot: slot,
            playerName: snapshot.playerName,
            currentStage: snapshot.currentStage,
            playerLevel: snapshot.player.level,
            playerCurrentHP: snapshot.player.hp,
            capturedGuestCount: snapshot.collection.capturedGuestIDs.count,
            lastModifiedAt: lastModifiedAt
        )
    }

    public func listSlots(includingAutosave: Bool = false) throws -> [SaveSlotSummary] {
        let slots = SaveSlot.allCases.filter { includingAutosave || $0 != .autosave }
        return try slots.compactMap(summary(for:))
            .sorted { $0.lastModifiedAt > $1.lastModifiedAt }
    }

    public func delete(_ slot: SaveSlot) throws {
        let fileURL = fileURL(for: slot)
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return
        }

        try FileManager.default.removeItem(at: fileURL)
    }

    private func fileURL(for slot: SaveSlot) -> URL {
        rootDirectory.appendingPathComponent("\(slot.rawValue).json")
    }
}
