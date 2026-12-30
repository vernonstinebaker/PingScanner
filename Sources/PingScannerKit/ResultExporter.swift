import Foundation

public struct ScanExportPayload: Equatable, Sendable, Codable {
    public let exportedAt: Date
    public let cidr: String
    public let summary: ScanSummary
    public let results: [HostScanResult]

    public init(exportedAt: Date = Date(), cidr: String, summary: ScanSummary, results: [HostScanResult]) {
        self.exportedAt = exportedAt
        self.cidr = cidr
        self.summary = summary
        self.results = results
    }
}

public enum ResultExporter {
    public static func csv(from results: [HostScanResult]) -> String {
        var lines = ["address,status,latency_ms,detail"]
        lines.reserveCapacity(results.count + 1)

        let posixLocale = Locale(identifier: "en_US_POSIX")
        for result in results {
            let latencyString = result.latency.map {
                String(format: "%.2f", locale: posixLocale, max(0, $0 * 1000))
            } ?? ""
            let fields = [
                csvField(result.address),
                csvField(result.status.shortLabel),
                csvField(latencyString),
                csvField(result.status.displayText)
            ]
            lines.append(fields.joined(separator: ","))
        }

        return lines.joined(separator: "\n")
    }

    public static func json(from results: [HostScanResult], cidr: String, exportedAt: Date = Date()) throws -> Data {
        let payload = ScanExportPayload(
            exportedAt: exportedAt,
            cidr: cidr,
            summary: ScanSummary(results: results),
            results: results
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(payload)
    }

    private static func csvField(_ raw: String) -> String {
        if raw.contains(",") || raw.contains("\"") || raw.contains("\n") || raw.contains("\r") {
            let escaped = raw.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return raw
    }
}
