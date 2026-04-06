import Foundation

public struct AIRequestPolicy: Codable, Equatable, Sendable {
    public var timeoutInterval: TimeInterval
    public var allowsFallbackResponses: Bool

    public init(timeoutInterval: TimeInterval = 15, allowsFallbackResponses: Bool = true) {
        self.timeoutInterval = timeoutInterval
        self.allowsFallbackResponses = allowsFallbackResponses
    }
}
