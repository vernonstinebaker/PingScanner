import Foundation

public enum ScanEngine {
    public static func stream(
        addresses: [String],
        maxConcurrentPings: Int,
        timeout: TimeInterval,
        pinger: any HostPinging
    ) -> AsyncStream<HostScanResult> {
        let concurrency = max(1, maxConcurrentPings)
        return AsyncStream { continuation in
            let runner = Task {
                await withTaskGroup(of: HostScanResult.self) { group in
                    var iterator = addresses.makeIterator()

                    for _ in 0 ..< concurrency {
                        guard !Task.isCancelled, let address = iterator.next() else { break }
                        group.addTask {
                            await scanSingleHost(address: address, timeout: timeout, pinger: pinger)
                        }
                    }

                    while let result = await group.next() {
                        continuation.yield(result)
                        if Task.isCancelled {
                            group.cancelAll()
                            break
                        }
                        if let nextAddress = iterator.next() {
                            group.addTask {
                                await scanSingleHost(address: nextAddress, timeout: timeout, pinger: pinger)
                            }
                        }
                    }
                }
                continuation.finish()
            }

            continuation.onTermination = { @Sendable _ in
                runner.cancel()
            }
        }
    }

    public static func scanSingleHost(
        address: String,
        timeout: TimeInterval,
        pinger: any HostPinging
    ) async -> HostScanResult {
        if Task.isCancelled {
            return HostScanResult(address: address, status: .cancelled, latency: nil)
        }
        let outcome = await pinger.ping(address: address, timeout: timeout)
        switch outcome {
        case let .reachable(latency):
            return HostScanResult(address: address, status: .reachable(latency: latency), latency: latency)
        case .unreachable:
            return HostScanResult(address: address, status: .unreachable, latency: nil)
        case let .error(message):
            return HostScanResult(address: address, status: .error(message), latency: nil)
        case .cancelled:
            return HostScanResult(address: address, status: .cancelled, latency: nil)
        }
    }
}
