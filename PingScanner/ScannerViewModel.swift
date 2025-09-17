import Foundation
import Combine
import SimplePingKit
import OSLog

@MainActor
final class ScannerViewModel: ObservableObject {
    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "plus.agility.PingScanner", category: "Scanner")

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

        // Diagnostic log: announce scan start and number of addresses
        Self.logger.info("startScan: cidr=\(self.cidrInput, privacy: .public) addresses=\(addresses.count) timeout=\(self.timeout) concurrency=\(self.maxConcurrentPings)")
        #if DEBUG && os(macOS)
        print("[DEBUG] startScan: cidr=\(cidrInput) addresses=\(addresses.count) timeout=\(timeout) concurrency=\(maxConcurrentPings)")
        #endif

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
            // Diagnostic: log finishing result
            Self.logger.info("finishIfNeeded host=\(result.address, privacy: .public) status=\(String(describing: result.status), privacy: .public) latency=\(String(describing: result.latency), privacy: .public)")
            #if DEBUG && os(macOS)
            print("[DEBUG] finishIfNeeded host=\(result.address) status=\(result.status) latency=\(String(describing: result.latency))")
            #endif
            continuation?.resume(returning: result)
        }

        return await withTaskCancellationHandler(operation: {
            return await withCheckedContinuation { (cont: CheckedContinuation<HostScanResult, Never>) in
                continuation = cont

                // Diagnostic: log when starting a ping for this host
                Self.logger.debug("pingHost start host=\(address, privacy: .public)")
                #if DEBUG && os(macOS)
                print("[DEBUG] pingHost start host=\(address)")
                #endif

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
                            let detailed = Self.detailedErrorDescription(from: error)
                            // Capture detailed error info (including NSError domain/code/userInfo when available)
                            Self.logger.error("[PingService][StateFailed] host=\(address, privacy: .public) -> \(detailed, privacy: .public)")
                            #if DEBUG && os(macOS)
                            print("[DEBUG] [PingService][StateFailed] host=\(address) -> \(detailed)")
                            #endif
                            Task { @MainActor in
                                finishIfNeeded(HostScanResult(address: address, status: .error(detailed), latency: nil))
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
                            let detailed = Self.detailedErrorDescription(from: error)
                            Self.logger.error("[PingService][EventFailed] host=\(address, privacy: .public) -> \(detailed, privacy: .public)")
                            #if DEBUG && os(macOS)
                            print("[DEBUG] [PingService][EventFailed] host=\(address) -> \(detailed)")
                            #endif
                            Task { @MainActor in
                                finishIfNeeded(HostScanResult(address: address, status: .error(detailed), latency: nil))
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

    // New helper: stringify detailed error info (including any NSError info) for logging
    private static func detailedErrorDescription(from anyError: Any) -> String {
        let basic = String(describing: anyError)
        if let nsError = anyError as? NSError {
            return "\(basic) (NSError domain=\(nsError.domain) code=\(nsError.code) userInfo=\(nsError.userInfo))"
        }
        // Try to reflect underlying NSError
        let mirror = Mirror(reflecting: anyError)
        if let child = mirror.children.first(where: { $0.label?.lowercased().contains("error") ?? false }) {
            if let innerNSError = child.value as? NSError {
                return "\(basic) (underlying NSError domain=\(innerNSError.domain) code=\(innerNSError.code) userInfo=\(innerNSError.userInfo))"
            }
        }
        return basic
    }
}
