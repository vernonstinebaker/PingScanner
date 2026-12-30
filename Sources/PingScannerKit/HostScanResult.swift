import Foundation

public struct HostScanResult: Identifiable, Equatable, Hashable, Sendable, Codable {
    public let id: UUID
    public let address: String
    public let status: HostStatus
    public let latency: TimeInterval?

    public init(id: UUID = UUID(), address: String, status: HostStatus, latency: TimeInterval?) {
        self.id = id
        self.address = address
        self.status = status
        self.latency = latency
    }

    public static func pending(_ address: String) -> HostScanResult {
        HostScanResult(address: address, status: .pending, latency: nil)
    }

    public func updating(status: HostStatus, latency: TimeInterval? = nil) -> HostScanResult {
        HostScanResult(id: id, address: address, status: status, latency: latency)
    }
}
