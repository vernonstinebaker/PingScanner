import Foundation

public enum HostPingOutcome: Equatable, Sendable {
    case reachable(latency: TimeInterval)
    case unreachable
    case error(String)
    case cancelled
}

public protocol HostPinging: Sendable {
    func ping(address: String, timeout: TimeInterval) async -> HostPingOutcome
}

public actor FakeHostPinger: HostPinging {
    private let outcomes: [String: HostPingOutcome]
    private let delayNanoseconds: UInt64
    private let defaultOutcome: HostPingOutcome

    private var activeCount = 0
    public private(set) var maxObservedConcurrency = 0
    public private(set) var startedCount = 0
    public private(set) var cancelledCount = 0

    public init(
        outcomes: [String: HostPingOutcome] = [:],
        delayNanoseconds: UInt64 = 0,
        defaultOutcome: HostPingOutcome = .unreachable
    ) {
        self.outcomes = outcomes
        self.delayNanoseconds = delayNanoseconds
        self.defaultOutcome = defaultOutcome
    }

    public func ping(address: String, timeout _: TimeInterval) async -> HostPingOutcome {
        if Task.isCancelled {
            cancelledCount += 1
            return .cancelled
        }

        startedCount += 1
        activeCount += 1
        if activeCount > maxObservedConcurrency {
            maxObservedConcurrency = activeCount
        }
        defer { activeCount -= 1 }

        if delayNanoseconds > 0 {
            do {
                try await Task.sleep(nanoseconds: delayNanoseconds)
            } catch {
                cancelledCount += 1
                return .cancelled
            }
        }

        if Task.isCancelled {
            cancelledCount += 1
            return .cancelled
        }

        return outcomes[address] ?? defaultOutcome
    }
}
