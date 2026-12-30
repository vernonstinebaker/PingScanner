import Foundation

public enum HostStatus: Equatable, Hashable, Sendable, Codable {
    case pending
    case reachable(latency: TimeInterval)
    case unreachable
    case error(String)
    case cancelled

    public var isReachable: Bool {
        if case .reachable = self { return true }
        return false
    }

    public var isUnreachable: Bool {
        if case .unreachable = self { return true }
        return false
    }

    public var isError: Bool {
        if case .error = self { return true }
        return false
    }

    public var isCancelled: Bool {
        if case .cancelled = self { return true }
        return false
    }

    public var isPending: Bool {
        if case .pending = self { return true }
        return false
    }

    public var isComplete: Bool {
        !isPending
    }

    public var isIssue: Bool {
        isError || isCancelled
    }

    public var shortLabel: String {
        switch self {
        case .pending:
            "pending"
        case .reachable:
            "reachable"
        case .unreachable:
            "unreachable"
        case .error:
            "error"
        case .cancelled:
            "cancelled"
        }
    }

    public var displayText: String {
        switch self {
        case .pending:
            "Pending"
        case let .reachable(latency):
            Self.formatLatency(latency)
        case .unreachable:
            "No response"
        case let .error(message):
            message
        case .cancelled:
            "Cancelled"
        }
    }

    public var systemImageName: String {
        switch self {
        case .pending:
            "clock"
        case .reachable:
            "checkmark.circle.fill"
        case .unreachable:
            "minus.circle"
        case .error:
            "exclamationmark.triangle.fill"
        case .cancelled:
            "pause.circle"
        }
    }

    public var sortRank: Int {
        switch self {
        case .reachable:
            0
        case .error:
            1
        case .pending:
            2
        case .unreachable:
            3
        case .cancelled:
            4
        }
    }

    public static func formatLatency(_ latency: TimeInterval) -> String {
        let milliseconds = max(0, latency * 1000)
        return String(format: "%.1f ms", locale: Locale(identifier: "en_US_POSIX"), milliseconds)
    }
}
