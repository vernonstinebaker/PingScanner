import Foundation

public enum ScanSortOrder: String, CaseIterable, Identifiable, Sendable, Codable {
    case ipAddress
    case status
    case latency

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .ipAddress:
            "IP Address"
        case .status:
            "Status"
        case .latency:
            "Latency"
        }
    }
}

public enum ScanStatusFilter: String, CaseIterable, Identifiable, Sendable, Codable {
    case all
    case active
    case unreachable
    case issues

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .all:
            "All"
        case .active:
            "Active"
        case .unreachable:
            "No Response"
        case .issues:
            "Issues"
        }
    }
}

public struct ScanConfiguration: Equatable, Sendable, Codable {
    public static let defaultCIDR = "192.0.2.0/24"
    public static let concurrencyRange = 1 ... 64
    public static let timeoutRange: ClosedRange<TimeInterval> = 0.5 ... 5.0
    public static let timeoutTenthsRange = 5 ... 50

    public static let `default` = ScanConfiguration(
        cidr: defaultCIDR,
        maxConcurrentPings: 16,
        timeout: 1.5,
        showNoResponseHosts: true,
        sortOrder: .ipAddress
    )

    public var cidr: String
    public var maxConcurrentPings: Int {
        didSet {
            maxConcurrentPings = Self.clampConcurrency(maxConcurrentPings)
        }
    }

    public var timeout: TimeInterval {
        didSet {
            timeout = Self.clampTimeout(timeout)
        }
    }

    public var showNoResponseHosts: Bool
    public var sortOrder: ScanSortOrder

    public init(
        cidr: String = Self.defaultCIDR,
        maxConcurrentPings: Int = 16,
        timeout: TimeInterval = 1.5,
        showNoResponseHosts: Bool = true,
        sortOrder: ScanSortOrder = .ipAddress
    ) {
        self.cidr = cidr
        self.maxConcurrentPings = Self.clampConcurrency(maxConcurrentPings)
        self.timeout = Self.clampTimeout(timeout)
        self.showNoResponseHosts = showNoResponseHosts
        self.sortOrder = sortOrder
    }

    public var timeoutTenths: Int {
        get {
            Int((timeout * 10).rounded())
        }
        set {
            let clamped = min(Self.timeoutTenthsRange.upperBound, max(Self.timeoutTenthsRange.lowerBound, newValue))
            timeout = Double(clamped) / 10.0
        }
    }

    private static func clampConcurrency(_ value: Int) -> Int {
        min(concurrencyRange.upperBound, max(concurrencyRange.lowerBound, value))
    }

    private static func clampTimeout(_ value: TimeInterval) -> TimeInterval {
        guard value.isFinite else { return 1.5 }
        return min(timeoutRange.upperBound, max(timeoutRange.lowerBound, value))
    }
}
