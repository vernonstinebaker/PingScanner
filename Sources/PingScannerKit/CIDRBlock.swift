import Foundation

public enum CIDRError: Error, Equatable, Sendable, LocalizedError {
    case tooManyHosts(count: UInt64, limit: Int)

    public var errorDescription: String? {
        switch self {
        case let .tooManyHosts(count, limit):
            "Subnet contains \(count.formatted()) hosts, exceeding the \(limit.formatted())-host scan limit."
        }
    }
}

public struct CIDRBlock: Equatable, Hashable, Sendable, Codable {
    public static let maxScanHosts = 4096

    public let networkAddress: IPv4Address
    public let prefix: Int

    public init?(cidr: String) {
        let trimmed = cidr.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.split(separator: "/", omittingEmptySubsequences: false)
        guard parts.count == 2 else { return nil }

        let prefixString = parts[1]
        guard
            !prefixString.isEmpty,
            prefixString.count <= 2,
            prefixString.allSatisfy({ $0.isASCII && $0.isNumber }),
            prefixString.count == 1 || prefixString.first != "0",
            let prefixValue = Int(prefixString),
            (0 ... 32).contains(prefixValue),
            let base = IPv4Address(string: String(parts[0])) else
        {
            return nil
        }

        prefix = prefixValue
        let mask: UInt32 = prefixValue == 0 ? 0 : UInt32.max << (32 - prefixValue)
        networkAddress = IPv4Address(rawValue: base.rawValue & mask)
    }

    public var broadcastAddress: IPv4Address {
        let hostMask: UInt32 = prefix == 32 ? 0 : UInt32.max >> prefix
        return IPv4Address(rawValue: networkAddress.rawValue | hostMask)
    }

    public var canonicalCIDR: String {
        "\(networkAddress.stringValue)/\(prefix)"
    }

    public var totalAddressCount: UInt64 {
        UInt64(1) << UInt64(32 - prefix)
    }

    public var usableHostCount: UInt64 {
        switch prefix {
        case 32:
            1
        case 31:
            2
        default:
            totalAddressCount - 2
        }
    }

    public func contains(_ address: IPv4Address) -> Bool {
        address.rawValue >= networkAddress.rawValue && address.rawValue <= broadcastAddress.rawValue
    }

    public func hostAddresses(
        includeNetwork: Bool = false,
        includeBroadcast: Bool = false,
        maxCount: Int = CIDRBlock.maxScanHosts
    ) throws -> [String] {
        let effectiveIncludeNetwork = includeNetwork || prefix >= 31
        let effectiveIncludeBroadcast = includeBroadcast || prefix >= 31

        let expectedCount: UInt64 = if effectiveIncludeNetwork, effectiveIncludeBroadcast {
            totalAddressCount
        } else if effectiveIncludeNetwork || effectiveIncludeBroadcast {
            max(1, totalAddressCount - 1)
        } else {
            usableHostCount
        }

        guard expectedCount <= UInt64(max(0, maxCount)) else {
            throw CIDRError.tooManyHosts(count: expectedCount, limit: maxCount)
        }

        let startOffset: UInt64 = effectiveIncludeNetwork ? 0 : 1
        let endExclusive: UInt64 = effectiveIncludeBroadcast ? totalAddressCount : (totalAddressCount - 1)
        guard startOffset < endExclusive else { return [] }

        var addresses: [String] = []
        addresses.reserveCapacity(Int(endExclusive - startOffset))

        let base = UInt64(networkAddress.rawValue)
        for offset in startOffset ..< endExclusive {
            let value = UInt32(base + offset)
            addresses.append(IPv4Address(rawValue: value).stringValue)
        }
        return addresses
    }
}
