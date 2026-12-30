import Foundation
@testable import PingScanner
import PingScannerKit
import Testing

@Suite("ScannerViewModel orchestration, persistence, and race safety")
@MainActor
struct ScannerViewModelTests {
    private func makeIsolatedStore() throws -> (ScanPreferencesStore, () -> Void) {
        let suiteName = "com.pingscanner.apptests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        let cleanup: () -> Void = { defaults.removePersistentDomain(forName: suiteName) }
        return (ScanPreferencesStore(userDefaults: defaults), cleanup)
    }

    @Test func `Runs bounded scan, preserves row UUIDs, and updates summary`() async throws {
        let (store, cleanup) = try makeIsolatedStore()
        defer { cleanup() }

        let pinger = FakeHostPinger(
            outcomes: [
                "192.0.2.1": .reachable(latency: 0.005),
                "192.0.2.2": .unreachable,
                "192.0.2.5": .error("Network unreachable")
            ],
            delayNanoseconds: 1_000_000
        )

        let model = ScannerViewModel(pinger: pinger, preferencesStore: store)
        model.cidrInput = "192.0.2.0/29"
        model.startScan()

        let initialIDs = Dictionary(uniqueKeysWithValues: model.results.map { ($0.address, $0.id) })
        #expect(model.isScanning)
        #expect(model.results.count == 6)

        await waitUntil { !model.isScanning }

        #expect(model.summary.totalCount == 6)
        #expect(model.summary.activeCount == 1)
        #expect(model.summary.unreachableCount == 4)
        #expect(model.summary.errorCount == 1)
        #expect(model.summary.pendingCount == 0)
        #expect(model.cidrInput == "192.0.2.0/29")

        for result in model.results {
            #expect(result.id == initialIDs[result.address])
        }
    }

    @Test func `Rejects invalid and oversized CIDR blocks without starting scan`() throws {
        let (store, cleanup) = try makeIsolatedStore()
        defer { cleanup() }

        let model = ScannerViewModel(pinger: FakeHostPinger(), preferencesStore: store)
        model.cidrInput = "192.0.2.0//24"
        model.startScan()
        #expect(!model.isScanning)
        #expect(model.errorMessage != nil)
        #expect(model.results.isEmpty)

        model.cidrInput = "192.0.2.0/8"
        model.startScan()
        #expect(!model.isScanning)
        #expect(model.errorMessage?.contains("scan limit") == true)
        #expect(model.results.isEmpty)
    }

    @Test func `Cancelling and immediately restarting preserves the new scan generation`() async throws {
        let (store, cleanup) = try makeIsolatedStore()
        defer { cleanup() }

        let slowPinger = FakeHostPinger(
            outcomes: ["198.51.100.1": .reachable(latency: 0.012)],
            delayNanoseconds: 40_000_000
        )

        let model = ScannerViewModel(pinger: slowPinger, preferencesStore: store)
        model.cidrInput = "192.0.2.0/28"
        model.startScan()
        #expect(model.isScanning)

        model.cancelScan()
        model.cidrInput = "198.51.100.0/30"
        model.startScan()
        #expect(model.isScanning)

        try await Task.sleep(nanoseconds: 10_000_000)
        #expect(model.results.map(\.address) == ["198.51.100.1", "198.51.100.2"])

        await waitUntil { !model.isScanning }
        #expect(model.summary.activeCount == 1)
        #expect(model.summary.unreachableCount == 1)
        #expect(model.summary.cancelledCount == 0)
    }

    @Test func `Persists settings and preset CRUD across ViewModel instances`() throws {
        let (store, cleanup) = try makeIsolatedStore()
        defer { cleanup() }

        let model = ScannerViewModel(pinger: FakeHostPinger(), preferencesStore: store)
        model.cidrInput = "203.0.113.0/28"
        model.maxConcurrentPings = 32
        model.timeoutTenths = 25
        model.showNoResponseHosts = false
        model.sortOrder = .latency

        let added = try model.addPreset(name: "Staging", cidr: "203.0.113.5/28", notes: "Test block")
        #expect(added.cidr == "203.0.113.0/28")

        try model.updatePreset(id: added.id, name: "Staging Updated", cidr: "198.51.100.0/24", notes: "Moved")

        let relaunched = ScannerViewModel(pinger: FakeHostPinger(), preferencesStore: store)
        #expect(relaunched.cidrInput == "203.0.113.0/28")
        #expect(relaunched.maxConcurrentPings == 32)
        #expect(abs(relaunched.timeout - 2.5) < 0.0001)
        #expect(!relaunched.showNoResponseHosts)
        #expect(relaunched.sortOrder == .latency)
        #expect(relaunched.presets.count == 1)
        #expect(relaunched.presets.first?.name == "Staging Updated")
        #expect(relaunched.presets.first?.cidr == "198.51.100.0/24")

        relaunched.deletePreset(id: added.id)
        #expect(store.loadPresets().isEmpty)
    }

    @Test func `Filters, resets filters, detects subnet, and exports CSV/JSON`() throws {
        let (store, cleanup) = try makeIsolatedStore()
        defer { cleanup() }

        let model = ScannerViewModel(
            pinger: SyntheticFixtureHostPinger(delayNanoseconds: 0),
            preferencesStore: store,
            subnetDetector: { DetectedSubnet(interfaceName: "en0", cidr: "192.0.2.0/24", wasClamped: true) }
        )
        model.detectLocalSubnet()
        #expect(model.cidrInput == "192.0.2.0/24")
        #expect(model.infoMessage?.contains("narrowed") == true)

        model.loadSyntheticResults(GoldenFixtures.sampleResults(), scanning: false)
        model.statusFilter = .active
        #expect(model.hasActiveFilters)
        #expect(model.displayedResults.allSatisfy { $0.status.isReachable })

        let csv = model.csvExportString()
        #expect(csv.hasPrefix("address,status,latency_ms,detail\n"))
        let jsonData = try model.jsonExportData()
        #expect(!jsonData.isEmpty)

        model.resetFilters()
        #expect(!model.hasActiveFilters)
        #expect(model.displayedResults.count == model.results.count)
    }

    @Test func `Rescan updates only the requested host and demo launch args load fixtures`() async throws {
        let (store, cleanup) = try makeIsolatedStore()
        defer { cleanup() }

        let model = ScannerViewModel(
            pinger: FakeHostPinger(outcomes: ["192.0.2.4": .reachable(latency: 0.009)], delayNanoseconds: 0),
            preferencesStore: store
        )
        model.loadSyntheticResults(GoldenFixtures.sampleResults(), scanning: false)
        let target = try #require(model.results.first { $0.address == "192.0.2.4" })
        #expect(target.status == .unreachable)

        model.rescanHost(address: "192.0.2.4")
        await waitUntil {
            model.results.first { $0.address == "192.0.2.4" }?.status.isReachable == true
        }
        let updated = try #require(model.results.first { $0.address == "192.0.2.4" })
        #expect(updated.id == target.id)

        let demoModel = ScannerViewModel.makeFromLaunchArguments(["PingScanner", "--demo-fixtures"])
        #expect(!demoModel.results.isEmpty)
        #expect(!demoModel.presets.isEmpty)

        let emptyModel = ScannerViewModel.makeFromLaunchArguments(["PingScanner", "--demo-empty"])
        #expect(emptyModel.results.isEmpty)

        let errorModel = ScannerViewModel.makeFromLaunchArguments(["PingScanner", "--demo-error"])
        #expect(errorModel.errorMessage != nil)
    }

    private func waitUntil(timeoutSeconds: TimeInterval = 2.0, _ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(timeoutSeconds)
        while !condition(), Date() < deadline {
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
    }
}
