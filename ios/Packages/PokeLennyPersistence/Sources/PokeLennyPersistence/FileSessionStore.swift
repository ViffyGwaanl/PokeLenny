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

    private func fileURL(for slot: SaveSlot) -> URL {
        rootDirectory.appendingPathComponent("\(slot.rawValue).json")
    }
}
