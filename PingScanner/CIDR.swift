import Foundation
import Darwin

struct CIDRBlock: Equatable {
    let baseAddress: UInt32
    let prefix: Int

    init?(cidr: String) {
        let parts = cidr.split(separator: "/")
        guard parts.count == 2,
              let prefixValue = Int(parts[1]),
              (0...32).contains(prefixValue),
              let base = IPv4Parser.addressToUInt32(String(parts[0]))
        else {
            return nil
        }

        prefix = prefixValue
        let mask = prefix == 0 ? UInt32(0) : UInt32.max << (32 - prefix)
        baseAddress = base & mask
    }

    var totalHosts: Int {
        guard (0..<32).contains(prefix) else { return 1 }
        return Int(pow(2.0, Double(32 - prefix)))
    }

    func hostAddresses(includeNetwork: Bool = false, includeBroadcast: Bool = false) -> [String] {
        if prefix == 32 {
            return [IPv4Parser.uint32ToAddress(baseAddress)]
        }

        let hostBits = 32 - prefix
        let hostCount = 1 << hostBits
        var addresses: [String] = []
        addresses.reserveCapacity(hostCount)

        for index in 0..<hostCount {
            let address = baseAddress + UInt32(index)
            if index == 0 && !includeNetwork && hostCount > 1 { continue }
            if index == hostCount - 1 && !includeBroadcast && hostCount > 1 { continue }
            addresses.append(IPv4Parser.uint32ToAddress(address))
        }
        return addresses
    }
}

enum IPv4Parser {
    static func addressToUInt32(_ address: String) -> UInt32? {
        var sin = in_addr()
        let result = address.withCString { inet_pton(AF_INET, $0, &sin) }
        guard result == 1 else { return nil }
        return UInt32(bigEndian: sin.s_addr)
    }

    static func uint32ToAddress(_ value: UInt32) -> String {
        var addr = in_addr(s_addr: value.bigEndian)
        var buffer = [CChar](repeating: 0, count: Int(INET_ADDRSTRLEN))
        inet_ntop(AF_INET, &addr, &buffer, socklen_t(INET_ADDRSTRLEN))
        return String(cString: buffer)
    }
}
