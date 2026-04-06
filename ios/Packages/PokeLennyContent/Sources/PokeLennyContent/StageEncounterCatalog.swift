public struct StageEncounterGuest: Equatable, Sendable {
    public let id: String
    public let displayName: String

    public init(id: String, displayName: String) {
        self.id = id
        self.displayName = displayName
    }
}

public struct StageEncounterCatalog: Sendable {
    public let bundle: NativeContractBundle

    public init(bundle: NativeContractBundle) {
        self.bundle = bundle
    }

    public func guests(for stage: Int) -> [StageEncounterGuest] {
        guard let guestIDs = bundle.stages.first(where: { $0.stage == stage })?.guestIDs else {
            return []
        }

        return guestIDs.compactMap { guestID in
            guard let guest = bundle.guestsEn.first(where: { $0.id == guestID }) else {
                return nil
            }

            return StageEncounterGuest(id: guest.id, displayName: guest.displayName)
        }
    }
}
