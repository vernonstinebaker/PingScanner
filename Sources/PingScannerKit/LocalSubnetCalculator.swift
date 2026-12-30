import Foundation

public struct NetworkInterfaceInfo: Equatable, Sendable {
    public let name: String
    public let address: String
    public let netmask: String
    public let isUp: Bool
    public let isLoopback: Bool

    public init(name: String, address: String, netmask: String, isUp: Bool, isLoopback: Bool) {
        self.name = name
        self.address = address
        self.netmask = netmask
        self.isUp = isUp
        self.isLoopback = isLoopback
    }
}

public struct DetectedSubnet: Equatable, Sendable {
    public let interfaceName: String
    public let cidr: String
    public let wasClamped: Bool

    public init(interfaceName: String, cidr: String, wasClamped: Bool) {
        self.interfaceName = interfaceName
        self.cidr = cidr
        self.wasClamped = wasClamped
    }
}

public enum LocalSubnetCalculator {
    public static func preferredSubnet(from interfaces: [NetworkInterfaceInfo]) -> DetectedSubnet? {
        let candidates = interfaces.compactMap { interface -> (priority: Int, subnet: DetectedSubnet)? in
            guard
                interface.isUp,
                !interface.isLoopback,
                let ip = IPv4Address(string: interface.address),
                let mask = IPv4Address(string: interface.netmask),
                !isLoopbackAddress(ip),
                !isLinkLocalAddress(ip),
                let prefix = prefixLength(forMask: mask.rawValue) else
            {
                return nil
            }

            let effectivePrefix = max(prefix, 24)
            let clamped = effectivePrefix != prefix
            let rawCIDR = "\(ip.stringValue)/\(effectivePrefix)"
            guard let block = CIDRBlock(cidr: rawCIDR) else { return nil }

            let priority = interfacePriority(for: interface.name)
            return (priority, DetectedSubnet(
                interfaceName: interface.name,
                cidr: block.canonicalCIDR,
                wasClamped: clamped
            ))
        }

        return candidates.min { lhs, rhs in
            if lhs.priority != rhs.priority {
                return lhs.priority < rhs.priority
            }
            return lhs.subnet.interfaceName < rhs.subnet.interfaceName
        }?.subnet
    }

    private static func prefixLength(forMask mask: UInt32) -> Int? {
        let leadingOnes = (~mask).leadingZeroBitCount
        let expectedMask: UInt32 = leadingOnes == 0 ? 0 : UInt32.max << (32 - leadingOnes)
        guard mask == expectedMask, (0 ... 32).contains(leadingOnes) else { return nil }
        return leadingOnes
    }

    private static func isLoopbackAddress(_ address: IPv4Address) -> Bool {
        (address.rawValue >> 24) == 127
    }

    private static func isLinkLocalAddress(_ address: IPv4Address) -> Bool {
        (address.rawValue >> 16) == 0xA9FE
    }

    private static func interfacePriority(for name: String) -> Int {
        if name == "en0" { return 0 }
        if name.hasPrefix("en") { return 1 }
        if name.hasPrefix("bridge") { return 3 }
        return 2
    }
}
