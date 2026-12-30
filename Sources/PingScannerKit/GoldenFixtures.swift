import Foundation

/// Deterministic RFC 5737 documentation-range fixtures for tests, previews, UI tests, and screenshots.
public enum GoldenFixtures {
    public static let sampleCIDR = "192.0.2.0/28"
    public static let wideCIDR = "192.0.2.0/24"

    public static let defaultPresets: [ScanPreset] = [
        ScanPreset(name: "Core Segment", cidr: "192.0.2.0/28", notes: "Gateway, services, and DNS"),
        ScanPreset(name: "Lab Subnet", cidr: "198.51.100.0/24", notes: "Synthetic test block"),
        ScanPreset(name: "Staging VLAN", cidr: "203.0.113.0/24", notes: "Documentation range")
    ]

    public static let samplePingOutcomes: [String: HostPingOutcome] = [
        "192.0.2.1": .reachable(latency: 0.0018),
        "192.0.2.2": .reachable(latency: 0.0042),
        "192.0.2.3": .reachable(latency: 0.0067),
        "192.0.2.5": .reachable(latency: 0.0124),
        "192.0.2.6": .reachable(latency: 0.0189),
        "192.0.2.8": .reachable(latency: 0.0315),
        "192.0.2.9": .reachable(latency: 0.0482),
        "192.0.2.11": .error("Network unreachable"),
        "192.0.2.12": .reachable(latency: 0.0086),
        "192.0.2.14": .reachable(latency: 0.0894)
    ]

    public static func sampleResults() -> [HostScanResult] {
        guard
            let block = CIDRBlock(cidr: sampleCIDR),
            let addresses = try? block.hostAddresses() else
        {
            return []
        }
        return addresses.map { address in
            switch samplePingOutcomes[address] ?? .unreachable {
            case let .reachable(latency):
                HostScanResult(address: address, status: .reachable(latency: latency), latency: latency)
            case .unreachable:
                HostScanResult(address: address, status: .unreachable, latency: nil)
            case let .error(message):
                HostScanResult(address: address, status: .error(message), latency: nil)
            case .cancelled:
                HostScanResult(address: address, status: .cancelled, latency: nil)
            }
        }
    }

    public static func scanningResults() -> [HostScanResult] {
        let base = sampleResults()
        return base.enumerated().map { index, result in
            if index >= 8 {
                return result.updating(status: .pending, latency: nil)
            }
            return result
        }
    }
}
