import Foundation
import PingScannerKit

struct SyntheticFixtureHostPinger: HostPinging, Sendable {
    let outcomes: [String: HostPingOutcome]
    let delayNanoseconds: UInt64

    init(
        outcomes: [String: HostPingOutcome] = GoldenFixtures.samplePingOutcomes,
        delayNanoseconds: UInt64 = 35_000_000
    ) {
        self.outcomes = outcomes
        self.delayNanoseconds = delayNanoseconds
    }

    func ping(address: String, timeout _: TimeInterval) async -> HostPingOutcome {
        if Task.isCancelled {
            return .cancelled
        }
        if delayNanoseconds > 0 {
            do {
                try await Task.sleep(nanoseconds: delayNanoseconds)
            } catch {
                return .cancelled
            }
        }
        return outcomes[address] ?? .unreachable
    }
}
