import Foundation

struct HostScanResult: Identifiable, Equatable {
    let id: UUID
    let address: String
    let status: HostStatus
    let latency: TimeInterval?

    init(id: UUID = UUID(), address: String, status: HostStatus, latency: TimeInterval?) {
        self.id = id
        self.address = address
        self.status = status
        self.latency = latency
    }

    static func pending(_ address: String) -> HostScanResult {
        HostScanResult(address: address, status: .pending, latency: nil)
    }

    func updating(status: HostStatus, latency: TimeInterval? = nil) -> HostScanResult {
        HostScanResult(id: id, address: address, status: status, latency: latency)
    }
}

enum HostStatus: Equatable {
    case pending
    case reachable(latency: TimeInterval)
    case unreachable
    case error(String)
    case cancelled

    var displayText: String {
        switch self {
        case .pending:
            return "Pending"
        case .reachable(let latency):
            return String(format: "Reachable (%.2f ms)", latency * 1_000)
        case .unreachable:
            return "No response"
        case .error(let message):
            return message
        case .cancelled:
            return "Cancelled"
        }
    }

    var systemImageName: String {
        switch self {
        case .pending:
            return "clock"
        case .reachable:
            return "checkmark.circle.fill"
        case .unreachable:
            return "exclamationmark.triangle"
        case .error:
            return "xmark.octagon"
        case .cancelled:
            return "pause.circle"
        }
    }
}
