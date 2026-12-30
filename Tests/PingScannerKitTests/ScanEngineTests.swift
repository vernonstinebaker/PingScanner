import Foundation
@testable import PingScannerKit
import Testing

@Suite("Bounded scan engine and cancellation behavior")
struct ScanEngineTests {
    @Test func `Respects concurrency ceiling and reports every host outcome`() async {
        let addresses = ["192.0.2.1", "192.0.2.2", "192.0.2.3", "192.0.2.4", "192.0.2.5", "192.0.2.6"]
        let pinger = FakeHostPinger(
            outcomes: [
                "192.0.2.1": .reachable(latency: 0.011),
                "192.0.2.3": .reachable(latency: 0.022),
                "192.0.2.5": .error("Permission denied")
            ],
            delayNanoseconds: 15_000_000
        )

        var collected: [HostScanResult] = []
        for await result in ScanEngine.stream(
            addresses: addresses,
            maxConcurrentPings: 2,
            timeout: 1.0,
            pinger: pinger
        ) {
            collected.append(result)
        }

        let maxObserved = await pinger.maxObservedConcurrency
        #expect(maxObserved <= 2)
        #expect(maxObserved >= 1)
        #expect(collected.count == 6)

        let byAddress = Dictionary(uniqueKeysWithValues: collected.map { ($0.address, $0.status) })
        #expect(byAddress["192.0.2.1"] == .reachable(latency: 0.011))
        #expect(byAddress["192.0.2.2"] == .unreachable)
        #expect(byAddress["192.0.2.3"] == .reachable(latency: 0.022))
        #expect(byAddress["192.0.2.5"] == .error("Permission denied"))
    }

    @Test func `Cancelling the consuming task stops launching remaining hosts`() async {
        let addresses = (1 ... 20).map { "192.0.2.\($0)" }
        let pinger = FakeHostPinger(
            outcomes: [:],
            delayNanoseconds: 200_000_000
        )

        let task = Task {
            for await _ in ScanEngine.stream(
                addresses: addresses,
                maxConcurrentPings: 2,
                timeout: 2.0,
                pinger: pinger
            ) {}
        }

        try? await Task.sleep(nanoseconds: 30_000_000)
        task.cancel()
        await task.value

        let started = await pinger.startedCount
        #expect(started < addresses.count)
    }

    @Test func `Preset validation rejects duplicate or invalid CIDR strings`() {
        #expect(throws: ScanPresetValidationError.emptyName) {
            _ = try ScanPreset.validated(name: "   ", cidr: "192.0.2.0/24", existing: [])
        }
        #expect(throws: ScanPresetValidationError.invalidCIDR) {
            _ = try ScanPreset.validated(name: "Broken", cidr: "not-a-cidr", existing: [])
        }
        let existing = [ScanPreset(name: "Doc Net", cidr: "192.0.2.0/24")]
        #expect(throws: ScanPresetValidationError.duplicateCIDR("192.0.2.0/24")) {
            _ = try ScanPreset.validated(name: "Duplicate", cidr: "192.0.2.42/24", existing: existing)
        }
    }
}
