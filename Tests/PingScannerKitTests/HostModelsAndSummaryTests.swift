import Foundation
@testable import PingScannerKit
import Testing

@Suite("Host models, summary stats, and query filtering/sorting")
struct HostModelsAndSummaryTests {
    @Test func `Updating a HostScanResult preserves its stable UUID identity`() {
        let initial = HostScanResult.pending("192.0.2.1")
        let updated = initial.updating(status: .reachable(latency: 0.0124), latency: 0.0124)

        #expect(updated.id == initial.id)
        #expect(updated.address == "192.0.2.1")
        #expect(updated.latency == 0.0124)
        #expect(updated.status.isReachable)
        #expect(updated.status.isComplete)
        #expect(updated.status.displayText == "12.4 ms")
    }

    @Test func `Summarizes every status bucket and latency statistics accurately`() {
        let results = [
            HostScanResult(address: "192.0.2.1", status: .reachable(latency: 0.010), latency: 0.010),
            HostScanResult(address: "192.0.2.2", status: .reachable(latency: 0.020), latency: 0.020),
            HostScanResult(address: "192.0.2.3", status: .reachable(latency: 0.030), latency: 0.030),
            HostScanResult(address: "192.0.2.4", status: .unreachable, latency: nil),
            HostScanResult(address: "192.0.2.5", status: .error("Permission denied"), latency: nil),
            HostScanResult(address: "192.0.2.6", status: .cancelled, latency: nil),
            HostScanResult(address: "192.0.2.7", status: .pending, latency: nil)
        ]

        let summary = ScanSummary(results: results)
        #expect(summary.totalCount == 7)
        #expect(summary.activeCount == 3)
        #expect(summary.unreachableCount == 1)
        #expect(summary.errorCount == 1)
        #expect(summary.cancelledCount == 1)
        #expect(summary.pendingCount == 1)
        #expect(summary.completedCount == 6)
        #expect(abs(summary.progress - (6.0 / 7.0)) < 0.0001)

        #expect(abs((summary.minLatency ?? -1) - 0.010) < 0.0001)
        #expect(abs((summary.maxLatency ?? -1) - 0.030) < 0.0001)
        #expect(abs((summary.averageLatency ?? -1) - 0.020) < 0.0001)
    }

    @Test func `Handles empty summary cleanly with zero progress and nil latency`() {
        let summary = ScanSummary(results: [])
        #expect(summary.totalCount == 0)
        #expect(summary.completedCount == 0)
        #expect(summary.progress == 0)
        #expect(summary.averageLatency == nil)
        #expect(summary.minLatency == nil)
        #expect(summary.maxLatency == nil)
    }

    @Test func `Filters by status, no-response toggle, search query, and sorts numerically`() {
        let results = [
            HostScanResult(address: "192.0.2.10", status: .reachable(latency: 0.045), latency: 0.045),
            HostScanResult(address: "192.0.2.2", status: .reachable(latency: 0.005), latency: 0.005),
            HostScanResult(address: "192.0.2.3", status: .unreachable, latency: nil),
            HostScanResult(address: "192.0.2.4", status: .error("Network error"), latency: nil)
        ]

        let hiddenUnreachable = ScanResultsQuery.apply(
            results: results,
            showNoResponseHosts: false,
            statusFilter: .all,
            searchQuery: "",
            sortOrder: .ipAddress
        )
        #expect(hiddenUnreachable.map(\.address) == ["192.0.2.2", "192.0.2.4", "192.0.2.10"])

        let issuesOnly = ScanResultsQuery.apply(
            results: results,
            showNoResponseHosts: true,
            statusFilter: .issues,
            searchQuery: "",
            sortOrder: .ipAddress
        )
        #expect(issuesOnly.map(\.address) == ["192.0.2.4"])

        let byLatency = ScanResultsQuery.apply(
            results: results,
            showNoResponseHosts: true,
            statusFilter: .all,
            searchQuery: "",
            sortOrder: .latency
        )
        #expect(byLatency.prefix(2).map(\.address) == ["192.0.2.2", "192.0.2.10"])

        let searched = ScanResultsQuery.apply(
            results: results,
            showNoResponseHosts: true,
            statusFilter: .all,
            searchQuery: "network",
            sortOrder: .ipAddress
        )
        #expect(searched.map(\.address) == ["192.0.2.4"])
    }
}
