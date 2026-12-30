import Foundation
import OSLog
import PingScannerKit

extension ScannerViewModel {
    static let executionLogger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "plus.agility.PingScanner",
        category: "Scanner"
    )

    func loadSyntheticResults(_ fixtureResults: [HostScanResult], scanning: Bool) {
        cancelScan()
        replaceResults(fixtureResults)
        isScanning = scanning
        errorMessage = nil
        infoMessage = nil
    }

    func startScan() {
        guard !isScanning else { return }
        guard let block = CIDRBlock(cidr: cidrInput) else {
            errorMessage = "Enter a valid IPv4 CIDR block (for example, 192.0.2.0/24)."
            return
        }

        let addresses: [String]
        do {
            addresses = try block.hostAddresses()
        } catch {
            errorMessage = error.localizedDescription
            return
        }

        guard !addresses.isEmpty else {
            errorMessage = "This CIDR block has no scannable hosts."
            return
        }

        Self.executionLogger.info(
            "Starting scan cidr=\(block.canonicalCIDR, privacy: .public) hosts=\(addresses.count) concurrency=\(self.maxConcurrentPings)"
        )
        launchScanStream(block: block, addresses: addresses)
    }

    func cancelScan() {
        let hadActiveScan = isScanning || scanTask != nil
        activeScanGeneration = nil
        let task = scanTask
        scanTask = nil
        task?.cancel()
        cancelAllRescans()
        isScanning = false
        if hadActiveScan {
            markPendingAsCancelled()
        }
    }

    func clearResults() {
        cancelScan()
        replaceResults([])
        selectedResultID = nil
        errorMessage = nil
        infoMessage = nil
    }

    func rescanHost(address: String) {
        guard !isScanning, let index = indexByAddress[address] else { return }
        rescanTasks[address]?.cancel()

        updateResult(at: index, with: results[index].updating(status: .pending, latency: nil))

        let hostTimeout = timeout
        let activePinger = pinger
        let task = Task { [weak self] in
            let updated = await ScanEngine.scanSingleHost(address: address, timeout: hostTimeout, pinger: activePinger)
            guard let self, !Task.isCancelled else { return }
            applyHostResult(updated)
            rescanTasks.removeValue(forKey: address)
        }
        rescanTasks[address] = task
    }

    func recomputeDisplayedResults() {
        setDisplayedResults(
            ScanResultsQuery.apply(
                results: results,
                showNoResponseHosts: showNoResponseHosts,
                statusFilter: statusFilter,
                searchQuery: searchQuery,
                sortOrder: sortOrder
            )
        )
    }

    func persistConfiguration() {
        guard persistChanges else { return }
        let config = ScanConfiguration(
            cidr: cidrInput,
            maxConcurrentPings: maxConcurrentPings,
            timeout: timeout,
            showNoResponseHosts: showNoResponseHosts,
            sortOrder: sortOrder
        )
        preferencesStore.saveConfiguration(config)
    }

    func rebuildIndex() {
        var mapping: [String: Int] = [:]
        mapping.reserveCapacity(results.count)
        for (index, result) in results.enumerated() {
            mapping[result.address] = index
        }
        indexByAddress = mapping
    }

    private func launchScanStream(block: CIDRBlock, addresses: [String]) {
        cancelAllRescans()
        let generation = UUID()
        activeScanGeneration = generation
        errorMessage = nil
        infoMessage = nil
        cidrInput = block.canonicalCIDR
        replaceResults(addresses.map { HostScanResult.pending($0) })
        isScanning = true

        let concurrency = maxConcurrentPings
        let hostTimeout = timeout
        let activePinger = pinger

        scanTask = Task { [weak self] in
            for await hostResult in ScanEngine.stream(
                addresses: addresses,
                maxConcurrentPings: concurrency,
                timeout: hostTimeout,
                pinger: activePinger
            ) {
                guard let self, activeScanGeneration == generation else { return }
                applyHostResult(hostResult)
            }
            guard let self, activeScanGeneration == generation else { return }
            finishScan(generation: generation, wasCancelled: Task.isCancelled)
        }
    }

    private func applyHostResult(_ newResult: HostScanResult) {
        guard let index = indexByAddress[newResult.address] else { return }
        updateResult(at: index, with: results[index].updating(status: newResult.status, latency: newResult.latency))
    }

    private func finishScan(generation: UUID, wasCancelled: Bool) {
        guard activeScanGeneration == generation else { return }
        if wasCancelled { markPendingAsCancelled() }
        isScanning = false
        scanTask = nil
        activeScanGeneration = nil
    }

    private func markPendingAsCancelled() {
        let updated = results.map { result in
            result.status.isPending ? result.updating(status: .cancelled, latency: nil) : result
        }
        replaceResults(updated)
    }

    private func cancelAllRescans() {
        rescanTasks.values.forEach { $0.cancel() }
        rescanTasks.removeAll()
    }
}
