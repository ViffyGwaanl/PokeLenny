public struct StageEncounterGuest: Equatable, Sendable {
    public let id: String
    public let displayName: String
    public let locale: String?

    public init(id: String, displayName: String, locale: String? = nil) {
        self.id = id
        self.displayName = displayName
        self.locale = locale
    }
}

public struct StageEncounterCatalog: Sendable {
    public let bundle: NativeContractBundle
    private let localizedGuestCatalog: LocalizedGuestCatalog

    public init(bundle: NativeContractBundle) {
        self.bundle = bundle
        self.localizedGuestCatalog = LocalizedGuestCatalog(bundle: bundle)
    }

    public func guests(for stage: Int, preferredLocaleIdentifier: String = "en") -> [StageEncounterGuest] {
        guard let guestIDs = bundle.stages.first(where: { $0.stage == stage })?.guestIDs else {
            return []
        }

        return guestIDs.compactMap { guestID in
            guard let guest = localizedGuestCatalog.guest(for: guestID, preferredLocaleIdentifier: preferredLocaleIdentifier) else {
                return nil
            }

            return StageEncounterGuest(id: guest.id, displayName: guest.displayName, locale: guest.locale)
        }
    }
}
