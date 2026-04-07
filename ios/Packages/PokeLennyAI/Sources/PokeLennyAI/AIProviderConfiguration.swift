public struct AIProviderConfiguration: Codable, Equatable, Sendable {
    public var profile: AIProviderProfile
    public var requestPolicy: AIRequestPolicy
    public var isEnabled: Bool

    public init(
        profile: AIProviderProfile,
        requestPolicy: AIRequestPolicy = AIRequestPolicy(),
        isEnabled: Bool = true
    ) {
        self.profile = profile
        self.requestPolicy = requestPolicy
        self.isEnabled = isEnabled
    }

    public static func `default`(for provider: AIProvider) -> AIProviderConfiguration {
        AIProviderConfiguration(profile: .defaultProfile(for: provider))
    }

    public func validated() throws -> AIProviderConfiguration {
        AIProviderConfiguration(
            profile: try profile.validated(),
            requestPolicy: requestPolicy,
            isEnabled: isEnabled
        )
    }
}
