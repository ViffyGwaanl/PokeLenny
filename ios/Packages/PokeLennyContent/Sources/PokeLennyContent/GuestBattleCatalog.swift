public struct GuestBattleProfile: Equatable, Sendable {
    public let id: String
    public let displayName: String
    public let title: String?
    public let avatarPath: String?
    public let episodeURL: String?
    public let episodeTitle: String?
    public let locale: String?
    public let questions: [GuestQuestionPayload]

    public init(
        id: String,
        displayName: String,
        title: String?,
        avatarPath: String?,
        episodeURL: String?,
        episodeTitle: String?,
        locale: String?,
        questions: [GuestQuestionPayload]
    ) {
        self.id = id
        self.displayName = displayName
        self.title = title
        self.avatarPath = avatarPath
        self.episodeURL = episodeURL
        self.episodeTitle = episodeTitle
        self.locale = locale
        self.questions = questions
    }
}

public struct GuestBattleCatalog: Sendable {
    public let bundle: NativeContractBundle
    private let localizedGuestCatalog: LocalizedGuestCatalog

    public init(bundle: NativeContractBundle) {
        self.bundle = bundle
        self.localizedGuestCatalog = LocalizedGuestCatalog(bundle: bundle)
    }

    public func profile(for guestID: String, preferredLocaleIdentifier: String = "en") -> GuestBattleProfile? {
        guard let guest = localizedGuestCatalog.guest(for: guestID, preferredLocaleIdentifier: preferredLocaleIdentifier) else {
            return nil
        }

        return GuestBattleProfile(
            id: guest.id,
            displayName: guest.displayName,
            title: guest.title,
            avatarPath: guest.avatarPath,
            episodeURL: guest.episodeURL,
            episodeTitle: guest.episodeTitle,
            locale: guest.locale,
            questions: guest.questions
        )
    }
}
