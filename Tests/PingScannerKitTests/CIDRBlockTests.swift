import Foundation
@testable import PingScannerKit
import Testing

@Suite("CIDRBlock parsing, bounds, and safety caps")
struct CIDRBlockTests {
    @Test func `Masks host bits down to canonical network address`() throws {
        let block = try #require(CIDRBlock(cidr: "192.0.2.42/24"))
        #expect(block.networkAddress.stringValue == "192.0.2.0")
        #expect(block.broadcastAddress.stringValue == "192.0.2.255")
        #expect(block.prefix == 24)
        #expect(block.canonicalCIDR == "192.0.2.0/24")
        #expect(block.totalAddressCount == 256)
        #expect(block.usableHostCount == 254)
    }

    @Test func `Handles /32 single-host and /31 RFC 3021 point-to-point blocks`() throws {
        let single = try #require(CIDRBlock(cidr: "192.0.2.7/32"))
        #expect(single.totalAddressCount == 1)
        #expect(single.usableHostCount == 1)
        #expect(try single.hostAddresses() == ["192.0.2.7"])

        let pointToPoint = try #require(CIDRBlock(cidr: "192.0.2.10/31"))
        #expect(pointToPoint.totalAddressCount == 2)
        #expect(pointToPoint.usableHostCount == 2)
        #expect(try pointToPoint.hostAddresses() == ["192.0.2.10", "192.0.2.11"])
    }

    @Test func `Includes network and broadcast only when requested for /30`() throws {
        let block = try #require(CIDRBlock(cidr: "198.51.100.4/30"))
        #expect(try block.hostAddresses() == ["198.51.100.5", "198.51.100.6"])
        #expect(
            try block.hostAddresses(includeNetwork: true, includeBroadcast: true)
                == ["198.51.100.4", "198.51.100.5", "198.51.100.6", "198.51.100.7"]
        )
    }

    @Test func `Computes /0 and /8 counts without overflow and throws when exceeding scan cap`() throws {
        let allIPv4 = try #require(CIDRBlock(cidr: "0.0.0.0/0"))
        #expect(allIPv4.totalAddressCount == 4_294_967_296)
        #expect(allIPv4.usableHostCount == 4_294_967_294)
        #expect(allIPv4.networkAddress.stringValue == "0.0.0.0")
        #expect(allIPv4.broadcastAddress.stringValue == "255.255.255.255")

        #expect(throws: CIDRError.tooManyHosts(count: 4_294_967_294, limit: CIDRBlock.maxScanHosts)) {
            _ = try allIPv4.hostAddresses()
        }

        let slash20 = try #require(CIDRBlock(cidr: "203.0.112.0/20"))
        #expect(slash20.usableHostCount == 4094)
        let addresses = try slash20.hostAddresses()
        #expect(addresses.count == 4094)
        #expect(addresses.first == "203.0.112.1")
        #expect(addresses.last == "203.0.127.254")

        let slash19 = try #require(CIDRBlock(cidr: "203.0.128.0/19"))
        #expect(throws: CIDRError.tooManyHosts(count: 8190, limit: CIDRBlock.maxScanHosts)) {
            _ = try slash19.hostAddresses()
        }
    }

    @Test func `Accepts outer whitespace when trimmed but rejects malformed CIDR syntax`() throws {
        let trimmed = try #require(CIDRBlock(cidr: "  192.0.2.1/28  "))
        #expect(trimmed.canonicalCIDR == "192.0.2.0/28")

        let invalid = [
            "",
            "192.0.2.0",
            "192.0.2.0//24",
            "192.0.2.0/24/1",
            "192.0.2.0/+24",
            "192.0.2.0/-1",
            "192.0.2.0/33",
            "192.0.2.0/024",
            "192.0.2.0/abc",
            "192.0.2.0/ 24",
            "192.0.2.0 /24",
            "999.0.2.0/24",
            "192.0.2.0/"
        ]
        for value in invalid {
            #expect(CIDRBlock(cidr: value) == nil, "Expected invalid CIDR for '\(value)'")
        }
    }

    @Test func `Checks IPv4 containment accurately`() throws {
        let block = try #require(CIDRBlock(cidr: "198.51.100.0/24"))
        #expect(try block.contains(#require(IPv4Address(string: "198.51.100.0"))))
        #expect(try block.contains(#require(IPv4Address(string: "198.51.100.255"))))
        #expect(try !block.contains(#require(IPv4Address(string: "198.51.101.0"))))
    }
}
