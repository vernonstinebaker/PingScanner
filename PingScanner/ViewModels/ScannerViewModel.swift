import Foundation
import Observation
import OSLog
import PingScannerKit

@MainActor
@Observable
final class ScannerViewModel {
    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "plus.agility.PingScanner",
        category: "Scanner"
    )

    var cidrInput: String {
        didSet {
            if errorMessage != nil { errorMessage = nil }
            persistConfiguration()
        }
    }

    var maxConcurrentPings: Int {
        didSet {
            let clamped = min(
                ScanConfiguration.concurrencyRange.upperBound,
                max(ScanConfiguration.concurrencyRange.lowerBound, maxConcurrentPings)
            )
            if maxConcurrentPings != clamped {
                maxConcurrentPings = clamped
                return
            }
            persistConfiguration()
        }
    }

    var timeout: TimeInterval {
        didSet {
            let clamped = timeout.isFinite
                ? min(
                    ScanConfiguration.timeoutRange.upperBound,
                    max(ScanConfiguration.timeoutRange.lowerBound, timeout)
                )
                : 1.5
            if timeout != clamped {
                timeout = clamped
                return
            }
            persistConfiguration()
        }
    }

    var showNoResponseHosts: Bool {
        didSet {
            recomputeDisplayedResults()
            persistConfiguration()
        }
    }

    var statusFilter: ScanStatusFilter = .all {
        didSet { recomputeDisplayedResults() }
    }

    var searchQuery = "" {
        didSet { recomputeDisplayedResults() }
    }

    var sortOrder: ScanSortOrder {
        didSet {
            recomputeDisplayedResults()
            persistConfiguration()
        }
    }

    var selectedResultID: HostScanResult.ID?
    var errorMessage: String?
    var infoMessage: String?
    var isScanning = false

    private(set) var results: [HostScanResult] = []
    private(set) var displayedResults: [HostScanResult] = []
    private(set) var summary: ScanSummary = .empty
    var presets: [ScanPreset] = []

    var timeoutTenths: Int {
        get { Int((timeout * 10).rounded()) }
        set {
            let clamped = min(
                ScanConfiguration.timeoutTenthsRange.upperBound,
                max(ScanConfiguration.timeoutTenthsRange.lowerBound, newValue)
            )
            timeout = Double(clamped) / 10.0
        }
    }

    var hasActiveFilters: Bool {
        statusFilter != .all
            || !showNoResponseHosts
            || !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    let pinger: any HostPinging
    let preferencesStore: ScanPreferencesStore
    let subnetDetector: () -> DetectedSubnet?
    let persistChanges: Bool

    var indexByAddress: [String: Int] = [:]
    var scanTask: Task<Void, Never>?
    var activeScanGeneration: UUID?
    var rescanTasks: [String: Task<Void, Never>] = [:]

    init(
        pinger: any HostPinging = SimplePingHostPinger(),
        preferencesStore: ScanPreferencesStore = ScanPreferencesStore(),
        subnetDetector: @escaping () -> DetectedSubnet? = { LocalSubnetService.detectPreferredSubnet() },
        persistChanges: Bool = true
    ) {
        self.pinger = pinger
        self.preferencesStore = preferencesStore
        self.subnetDetector = subnetDetector
        self.persistChanges = persistChanges

        let config = preferencesStore.loadConfiguration()
        cidrInput = config.cidr
        maxConcurrentPings = config.maxConcurrentPings
        timeout = config.timeout
        showNoResponseHosts = config.showNoResponseHosts
        sortOrder = config.sortOrder
        presets = preferencesStore.loadPresets()
    }

    func resetFilters() {
        statusFilter = .all
        showNoResponseHosts = true
        searchQuery = ""
    }

    func dismissBanner() {
        errorMessage = nil
        infoMessage = nil
    }

    func replaceResults(_ newResults: [HostScanResult]) {
        results = newResults
        rebuildIndex()
        summary = ScanSummary(results: results)
        recomputeDisplayedResults()
    }

    func updateResult(at index: Int, with updated: HostScanResult) {
        results[index] = updated
        summary = ScanSummary(results: results)
        recomputeDisplayedResults()
    }

    func setDisplayedResults(_ newDisplayed: [HostScanResult]) {
        displayedResults = newDisplayed
    }

    func setSummary(_ newSummary: ScanSummary) {
        summary = newSummary
    }
}
