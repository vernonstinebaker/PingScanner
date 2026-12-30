import Foundation

public struct BuildVersionInfo: Equatable, Sendable {
    public let shortVersion: String
    public let buildNumber: String
    public let gitCommit: String

    public init(shortVersion: String, buildNumber: String, gitCommit: String) {
        self.shortVersion = shortVersion
        self.buildNumber = buildNumber
        self.gitCommit = gitCommit
    }

    public init(bundle: Bundle = .main) {
        self.init(infoDictionary: bundle.infoDictionary ?? [:])
    }

    public init(infoDictionary: [String: Any]) {
        shortVersion = Self.cleanString(infoDictionary["CFBundleShortVersionString"], fallback: "dev")
        buildNumber = Self.cleanString(infoDictionary["CFBundleVersion"], fallback: "0")
        gitCommit = Self.cleanString(infoDictionary["GitCommit"], fallback: "unknown")
    }

    public var formattedSummary: String {
        "\(shortVersion) (\(buildNumber), \(gitCommit))"
    }

    private static func cleanString(_ raw: Any?, fallback: String) -> String {
        guard let value = raw as? String else { return fallback }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
    }
}
