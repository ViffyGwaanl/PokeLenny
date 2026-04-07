public struct LocalizedGuestCatalog: Sendable {
    public let bundle: NativeContractBundle

    public init(bundle: NativeContractBundle) {
        self.bundle = bundle
    }

    public func guests(preferredLocaleIdentifier: String) -> [GuestPayload] {
        guard preferredLocaleIdentifier.lowercased().hasPrefix("zh") else {
            return bundle.guestsEn
        }

        let localizedByID = Dictionary(uniqueKeysWithValues: bundle.guestsZh.map { ($0.id, $0) })
        let englishIDs = Set(bundle.guestsEn.map(\.id))
        let mergedGuests = bundle.guestsEn.map { localizedByID[$0.id] ?? $0 }
        let localizedOnlyGuests = bundle.guestsZh.filter { !englishIDs.contains($0.id) }
        return mergedGuests + localizedOnlyGuests
    }

    public func guest(for guestID: String, preferredLocaleIdentifier: String) -> GuestPayload? {
        guests(preferredLocaleIdentifier: preferredLocaleIdentifier).first(where: { $0.id == guestID })
    }
}
