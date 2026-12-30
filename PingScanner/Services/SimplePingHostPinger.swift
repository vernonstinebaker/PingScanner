import Foundation
import OSLog
import PingScannerKit
import SimplePingKit

final class SimplePingHostPinger: HostPinging, Sendable {
    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "plus.agility.PingScanner",
        category: "Ping"
    )

    func ping(address: String, timeout: TimeInterval) async -> HostPingOutcome {
        await pingOnMain(address: address, timeout: timeout)
    }

    @MainActor
    private func pingOnMain(address: String, timeout: TimeInterval) async -> HostPingOutcome {
        let pending = PendingPing(address: address, timeout: timeout, logger: Self.logger)
        return await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                pending.start(continuation: continuation)
            }
        } onCancel: {
            Task { @MainActor in
                pending.cancel()
            }
        }
    }
}

@MainActor
private final class PendingPing {
    private let address: String
    private let timeout: TimeInterval
    private let logger: Logger

    private var service: PingService?
    private var continuation: CheckedContinuation<HostPingOutcome, Never>?
    private var isFinished = false

    init(address: String, timeout: TimeInterval, logger: Logger) {
        self.address = address
        self.timeout = timeout
        self.logger = logger
    }

    func start(continuation: CheckedContinuation<HostPingOutcome, Never>) {
        if isFinished {
            continuation.resume(returning: .cancelled)
            return
        }

        self.continuation = continuation
        let pingService = PingService()
        service = pingService

        let configuration = PingConfiguration(
            host: address,
            payloadSize: 32,
            interval: 0.5,
            timeout: timeout,
            maximumPings: 1
        )

        logger.debug("Ping start host=\(self.address, privacy: .public)")

        pingService.start(
            configuration: configuration,
            onStateChange: { [weak self] state in
                self?.handleStateChange(state)
            },
            onEvent: { [weak self] event in
                self?.handleEvent(event)
            }
        )
    }

    func cancel() {
        finish(with: .cancelled)
    }

    private func handleStateChange(_ state: PingState) {
        switch state {
        case let .failed(error):
            let message = Self.userFacingMessage(for: error)
            logger.error("Ping failed host=\(self.address, privacy: .public) reason=\(message, privacy: .public)")
            finish(with: .error(message))
        case .finished:
            finish(with: .unreachable)
        default:
            break
        }
    }

    private func handleEvent(_ event: PingEvent) {
        switch event.kind {
        case let .received(roundTrip, _, _):
            finish(with: .reachable(latency: roundTrip))
        case .timeout:
            finish(with: .unreachable)
        case let .failed(error):
            let message = Self.userFacingMessage(for: error)
            logger.error("Ping event failed host=\(self.address, privacy: .public) reason=\(message, privacy: .public)")
            finish(with: .error(message))
        case .sent:
            break
        }
    }

    private func finish(with outcome: HostPingOutcome) {
        guard !isFinished else { return }
        isFinished = true

        let activeService = service
        service = nil
        activeService?.stop()

        let activeContinuation = continuation
        continuation = nil
        activeContinuation?.resume(returning: outcome)
    }

    private static func userFacingMessage(for error: PingError) -> String {
        switch error {
        case .invalidHost:
            "Invalid host address"
        case .resolutionFailed:
            "Host resolution failed"
        case .permissionDenied:
            "ICMP permission denied"
        case let .networkFailure(description):
            description.isEmpty ? "Network failure" : description
        case .encoderFailure:
            "Packet encoding error"
        case .cancelled:
            "Cancelled"
        case let .other(description):
            description.isEmpty ? "Ping failed" : description
        }
    }
}
