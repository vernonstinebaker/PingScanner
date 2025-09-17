import Foundation
import Combine
import SimplePingKit

@MainActor
final class ScannerViewModel: ObservableObject {
    @Published var cidrInput: String = "192.168.1.0/24"
    @Published var isScanning: Bool = false
    @Published var results: [HostScanResult] = []
    @Published var errorMessage: String?
    @Published var completedCount: Int = 0

    var totalCount: Int { results.count }
    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }

    @Published var maxConcurrentPings: Int = 16
    @Published var timeout: TimeInterval = 1.5

    private var scanTask: Task<Void, Never>? {
        willSet { scanTask?.cancel() }
    }

    func startScan() {
        guard !isScanning else { return }
        guard let block = CIDRBlock(cidr: cidrInput) else {
            errorMessage = "Invalid CIDR notation"
            return
        }

        let addresses = block.hostAddresses()
        guard !addresses.isEmpty else {
            errorMessage = "No hosts inside this CIDR block"
            return
        }

        results = addresses.map { HostScanResult.pending($0) }
        completedCount = 0
        errorMessage = nil
        isScanning = true

        scanTask = Task { [weak self] in
            guard let self else { return }
            await self.performScan(for: addresses)
        }
    }

    func cancelScan() {
        scanTask?.cancel()
        scanTask = nil
        isScanning = false
        markPendingAsCancelled()
    }

    private func markPendingAsCancelled() {
        results = results.map { result in
            switch result.status {
            case .pending:
                return result.updating(status: .cancelled)
            default:
                return result
            }
        }
    }

    private func performScan(for addresses: [String]) async {
        let concurrency = max(1, maxConcurrentPings)
        await withTaskGroup(of: HostScanResult.self) { group in
            var iterator = addresses.makeIterator()

            for _ in 0..<concurrency {
                guard let address = iterator.next() else { break }
                group.addTask { await self.scanHost(address) }
            }

            while let result = await group.next() {
                updateResult(result)
                if Task.isCancelled {
                    group.cancelAll()
                    break
                }
                if let nextAddress = iterator.next() {
                    group.addTask { await self.scanHost(nextAddress) }
                }
            }
        }

        if Task.isCancelled {
            markPendingAsCancelled()
        }

        isScanning = false
        scanTask = nil
    }

    private func updateResult(_ newResult: HostScanResult) {
        if let index = results.firstIndex(where: { $0.address == newResult.address }) {
            results[index] = newResult
            completedCount += 1
        }
    }

    private func scanHost(_ address: String) async -> HostScanResult {
        if Task.isCancelled {
            return HostScanResult(address: address, status: .cancelled, latency: nil)
        }
        return await pingHost(address)
    }

    private func pingHost(_ address: String) async -> HostScanResult {
        var service: PingService? = nil
        var continuation: CheckedContinuation<HostScanResult, Never>? = nil
        var didResume = false

        func finishIfNeeded(_ result: HostScanResult) {
            guard !didResume else { return }
            didResume = true
            service?.stop()
            continuation?.resume(returning: result)
        }

        return await withTaskCancellationHandler(operation: {
            return await withCheckedContinuation { (cont: CheckedContinuation<HostScanResult, Never>) in
                continuation = cont

                let pingService = PingService()
                service = pingService

                let configuration = PingConfiguration(
                    host: address,
                    payloadSize: 32,
                    interval: 0.5,
                    timeout: timeout,
                    maximumPings: 1
                )

                pingService.start(
                    configuration: configuration,
                    onStateChange: { state in
                        switch state {
                        case .failed(let error):
                            Task { @MainActor in
                                finishIfNeeded(HostScanResult(address: address, status: .error(error.errorDescription), latency: nil))
                            }
                        case .finished:
                            Task { @MainActor in
                                finishIfNeeded(HostScanResult(address: address, status: .unreachable, latency: nil))
                            }
                        default:
                            break
                        }
                    },
                    onEvent: { event in
                        switch event.kind {
                        case .received(let roundTrip, _, _):
                            Task { @MainActor in
                                finishIfNeeded(HostScanResult(address: address, status: .reachable(latency: roundTrip), latency: roundTrip))
                            }
                        case .timeout:
                            Task { @MainActor in
                                finishIfNeeded(HostScanResult(address: address, status: .unreachable, latency: nil))
                            }
                        case .failed(let error):
                            Task { @MainActor in
                                finishIfNeeded(HostScanResult(address: address, status: .error(error.errorDescription), latency: nil))
                            }
                        default:
                            break
                        }
                    }
                )
            }
        }, onCancel: {
            Task { @MainActor in
                if !didResume {
                    didResume = true
                    service?.stop()
                    continuation?.resume(returning: HostScanResult(address: address, status: .cancelled, latency: nil))
                }
            }
        })
    }
}
