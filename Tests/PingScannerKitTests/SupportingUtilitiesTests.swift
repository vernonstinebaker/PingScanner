import Foundation
@testable import PingScannerKit
import Testing

@Suite("Configuration, presets, export, version info, and local subnet calculation")
struct SupportingUtilitiesTests {
    @Test func `Clamps concurrency and timeout values and projects timeoutTenths`() {
        var config = ScanConfiguration(cidr: "192.0.2.0/24", maxConcurrentPings: 200, timeout: 99)
        #expect(config.maxConcurrentPings == 64)
        #expect(config.timeout == 5.0)
        #expect(config.timeoutTenths == 50)

        config.timeoutTenths = 12
        #expect(abs(config.timeout - 1.2) < 0.0001)

        config = ScanConfiguration(cidr: "192.0.2.0/24", maxConcurrentPings: 0, timeout: 0.01)
        #expect(config.maxConcurrentPings == 1)
        #expect(config.timeout == 0.5)
    }

    @Test func `Persists and reloads configuration and presets using isolated UserDefaults suite`() throws {
        let suiteName = "com.pingscanner.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = ScanPreferencesStore(userDefaults: defaults)
        var config = ScanConfiguration.default
        config.cidr = "198.51.100.0/24"
        config.maxConcurrentPings = 24
        config.timeout = 2.0
        config.showNoResponseHosts = false
        config.sortOrder = .latency

        let presets = [
            ScanPreset(name: "Lab Segment", cidr: "198.51.100.0/24", notes: "Documentation net")
        ]

        store.saveConfiguration(config)
        store.savePresets(presets)

        let reloaded = ScanPreferencesStore(userDefaults: defaults)
        #expect(reloaded.loadConfiguration() == config)
        #expect(reloaded.loadPresets() == presets)
    }

    @Test func `Exports CSV with RFC 4180 escaping and round-trips JSON`() throws {
        let results = [
            HostScanResult(address: "192.0.2.1", status: .reachable(latency: 0.0123), latency: 0.0123),
            HostScanResult(address: "192.0.2.2", status: .error("Bad \"quote\", here"), latency: nil)
        ]

        let csv = ResultExporter.csv(from: results)
        let lines = csv.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        #expect(lines.first == "address,status,latency_ms,detail")
        #expect(lines[1] == "192.0.2.1,reachable,12.30,12.3 ms")
        #expect(lines[2] == "192.0.2.2,error,,\"Bad \"\"quote\"\", here\"")

        let jsonData = try ResultExporter.json(from: results, cidr: "192.0.2.0/24")
        let decoded = try JSONDecoder.iso8601.decode(ScanExportPayload.self, from: jsonData)
        #expect(decoded.cidr == "192.0.2.0/24")
        #expect(decoded.results.count == 2)
        #expect(decoded.summary.activeCount == 1)
    }

    @Test func `Formats fleet version stamp with commit hash and handles missing keys`() {
        let full = BuildVersionInfo(infoDictionary: [
            "CFBundleShortVersionString": "2026.12.30",
            "CFBundleVersion": "2026123001",
            "GitCommit": "a1b2c3d"
        ])
        #expect(full.shortVersion == "2026.12.30")
        #expect(full.buildNumber == "2026123001")
        #expect(full.gitCommit == "a1b2c3d")
        #expect(full.formattedSummary == "2026.12.30 (2026123001, a1b2c3d)")

        let fallback = BuildVersionInfo(infoDictionary: [:])
        #expect(fallback.shortVersion == "dev")
        #expect(fallback.buildNumber == "0")
        #expect(fallback.gitCommit == "unknown")
    }

    @Test func `Selects best active non-loopback non-link-local IPv4 interface CIDR`() {
        let interfaces = [
            NetworkInterfaceInfo(
                name: "lo0",
                address: "127.0.0.1",
                netmask: "255.0.0.0",
                isUp: true,
                isLoopback: true
            ),
            NetworkInterfaceInfo(
                name: "en1",
                address: "169.254.10.5",
                netmask: "255.255.0.0",
                isUp: true,
                isLoopback: false
            ),
            NetworkInterfaceInfo(
                name: "en2",
                address: "203.0.113.5",
                netmask: "255.255.255.0",
                isUp: false,
                isLoopback: false
            ),
            NetworkInterfaceInfo(
                name: "en0",
                address: "198.51.100.42",
                netmask: "255.255.255.0",
                isUp: true,
                isLoopback: false
            )
        ]

        let detected = LocalSubnetCalculator.preferredSubnet(from: interfaces)
        #expect(detected?.interfaceName == "en0")
        #expect(detected?.cidr == "198.51.100.0/24")
        #expect(detected?.wasClamped == false)
    }

    @Test func `Clamps oversized detected subnets to /24 centered on interface address`() {
        let interfaces = [
            NetworkInterfaceInfo(
                name: "en0",
                address: "198.51.100.42",
                netmask: "255.0.0.0",
                isUp: true,
                isLoopback: false
            )
        ]
        let detected = LocalSubnetCalculator.preferredSubnet(from: interfaces)
        #expect(detected?.cidr == "198.51.100.0/24")
        #expect(detected?.wasClamped == true)
    }
}

private extension JSONDecoder {
    static var iso8601: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
