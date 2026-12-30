import Darwin
import Foundation
import PingScannerKit

enum LocalSubnetService {
    static func detectPreferredSubnet() -> DetectedSubnet? {
        var firstInterface: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&firstInterface) == 0, let head = firstInterface else {
            return nil
        }
        defer { freeifaddrs(head) }

        var collected: [NetworkInterfaceInfo] = []
        var cursor: UnsafeMutablePointer<ifaddrs>? = head

        while let entry = cursor {
            let interface = entry.pointee
            cursor = interface.ifa_next

            guard
                let addrPointer = interface.ifa_addr,
                addrPointer.pointee.sa_family == UInt8(AF_INET),
                let maskPointer = interface.ifa_netmask,
                maskPointer.pointee.sa_family == UInt8(AF_INET),
                let address = ipv4String(from: addrPointer),
                let netmask = ipv4String(from: maskPointer) else
            {
                continue
            }

            let flags = Int32(interface.ifa_flags)
            let isUp = (flags & IFF_UP) != 0
            let isLoopback = (flags & IFF_LOOPBACK) != 0
            let nameBytes = Data(bytes: interface.ifa_name, count: strlen(interface.ifa_name))
            guard let name = String(bytes: nameBytes, encoding: .utf8) else {
                continue
            }

            collected.append(
                NetworkInterfaceInfo(
                    name: name,
                    address: address,
                    netmask: netmask,
                    isUp: isUp,
                    isLoopback: isLoopback
                )
            )
        }

        return LocalSubnetCalculator.preferredSubnet(from: collected)
    }

    private static func ipv4String(from pointer: UnsafePointer<sockaddr>) -> String? {
        pointer.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { sinPointer in
            var addr = sinPointer.pointee.sin_addr
            var buffer = [UInt8](repeating: 0, count: Int(INET_ADDRSTRLEN))
            guard inet_ntop(AF_INET, &addr, &buffer, socklen_t(INET_ADDRSTRLEN)) != nil else {
                return nil
            }
            let validBytes = Array(buffer.prefix { $0 != 0 })
            return String(bytes: validBytes, encoding: .utf8)
        }
    }
}
