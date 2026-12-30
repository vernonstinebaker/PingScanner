import Foundation
@testable import PingScannerKit
import Testing

@Suite("IPv4Address parsing and formatting")
struct IPv4AddressTests {
    @Test(arguments: [
        ("0.0.0.0", UInt32(0x0000_0000)),
        ("192.0.2.1", UInt32(0xC000_0201)),
        ("198.51.100.42", UInt32(0xC633_642A)),
        ("203.0.113.255", UInt32(0xCB00_71FF)),
        ("255.255.255.255", UInt32(0xFFFF_FFFF))
    ])
    func `Parses valid dotted-quad addresses and round-trips`(input: String, expected: UInt32) throws {
        let parsed = try #require(IPv4Address(string: input))
        #expect(parsed.rawValue == expected)
        #expect(parsed.stringValue == input)
        #expect(IPv4Address(rawValue: expected).stringValue == input)
    }

    @Test(arguments: [
        "",
        "   ",
        "192.0.2",
        "192.0.2.1.5",
        "192.0.2.256",
        "192.0.2.-1",
        "192.0.2.+1",
        "192.0.2.01",
        "01.0.2.1",
        "192.0.2.1 ",
        " 192.0.2.1",
        "192.0..1",
        "192.0.2.a",
        "192.0.2.1/24"
    ])
    func `Rejects malformed IPv4 strings`(input: String) {
        #expect(IPv4Address(string: input) == nil)
    }

    @Test func `Compares addresses numerically rather than lexicographically`() throws {
        let low = try #require(IPv4Address(string: "192.0.2.9"))
        let high = try #require(IPv4Address(string: "192.0.2.10"))
        #expect(low < high)
    }
}
