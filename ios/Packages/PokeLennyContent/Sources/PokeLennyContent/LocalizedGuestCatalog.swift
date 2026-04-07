public struct LocalizedGuestCatalog: Sendable {
    public let bundle: NativeContractBundle

    public init(bundle: NativeContractBundle) {
        self.bundle = bundle
    }

    public func guest(for guestID: String, preferredLocaleIdentifier: String) -> GuestPayload? {
        localizedGuests(for: preferredLocaleIdentifier).first(where: { $0.id == guestID })
            ?? bundle.guestsEn.first(where: { $0.id == guestID })
    }

    private func localizedGuests(for preferredLocaleIdentifier: String) -> [GuestPayload] {
        if preferredLocaleIdentifier.lowercased().hasPrefix("zh") {
            return bundle.guestsZh
        }

        return bundle.guestsEn
    }
}
