import Foundation

public struct ScanSummary: Equatable, Sendable, Codable {
    public let totalCount: Int
    public let activeCount: Int
    public let unreachableCount: Int
    public let errorCount: Int
    public let cancelledCount: Int
    public let pendingCount: Int
    public let minLatency: TimeInterval?
    public let maxLatency: TimeInterval?
    public let averageLatency: TimeInterval?

    public static let empty = ScanSummary(results: [])

    public init(results: [HostScanResult]) {
        totalCount = results.count
        var active = 0
        var unreachable = 0
        var errors = 0
        var cancelled = 0
        var pending = 0
        var latencySum: TimeInterval = 0
        var latencyMin: TimeInterval?
        var latencyMax: TimeInterval?

        for result in results {
            switch result.status {
            case let .reachable(latency):
                active += 1
                latencySum += latency
                latencyMin = latencyMin.map { min($0, latency) } ?? latency
                latencyMax = latencyMax.map { max($0, latency) } ?? latency
            case .unreachable:
                unreachable += 1
            case .error:
                errors += 1
            case .cancelled:
                cancelled += 1
            case .pending:
                pending += 1
            }
        }

        activeCount = active
        unreachableCount = unreachable
        errorCount = errors
        cancelledCount = cancelled
        pendingCount = pending
        minLatency = latencyMin
        maxLatency = latencyMax
        averageLatency = active > 0 ? latencySum / Double(active) : nil
    }

    public var completedCount: Int {
        totalCount - pendingCount
    }

    public var issuesCount: Int {
        errorCount + cancelledCount
    }

    public var progress: Double {
        guard totalCount > 0 else { return 0 }
        return min(1, max(0, Double(completedCount) / Double(totalCount)))
    }

    public var formattedAverageLatency: String {
        guard let averageLatency else { return "—" }
        return HostStatus.formatLatency(averageLatency)
    }
}
