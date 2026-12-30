import PingScannerKit
import SwiftUI

struct SummaryFooterBar: View {
    let summary: ScanSummary
    let isScanning: Bool
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                metricPill(
                    title: "Active",
                    value: summary.activeCount.formatted(),
                    color: .green
                )

                metricPill(
                    title: "No Response",
                    value: summary.unreachableCount.formatted(),
                    color: .orange
                )

                if summary.issuesCount > 0 {
                    metricPill(
                        title: "Issues",
                        value: summary.issuesCount.formatted(),
                        color: .red
                    )
                }

                if isScanning || summary.pendingCount > 0 {
                    metricPill(
                        title: "Pending",
                        value: summary.pendingCount.formatted(),
                        color: .secondary
                    )
                }

                Divider()
                    .frame(height: 16)

                HStack(spacing: 6) {
                    Text("Avg RTT")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text(summary.formattedAverageLatency)
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.primary)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Average round-trip latency")
                .accessibilityValue(summary.formattedAverageLatency)

                if let minRTT = summary.minLatency, let maxRTT = summary.maxLatency, horizontalSizeClass == .regular {
                    HStack(spacing: 6) {
                        Text("Range")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                        Text("\(HostStatus.formatLatency(minRTT)) – \(HostStatus.formatLatency(maxRTT))")
                            .font(.caption.weight(.semibold).monospacedDigit())
                            .foregroundStyle(.primary)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Round-trip latency range")
                    .accessibilityValue("\(HostStatus.formatLatency(minRTT)) to \(HostStatus.formatLatency(maxRTT))")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
        }
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.primary.opacity(0.08))
                .frame(height: 1)
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.primary.opacity(0.06))
                .frame(height: 1)
        }
        .accessibilityIdentifier("summary.footer")
    }

    private func metricPill(title: String, value: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
                .accessibilityHidden(true)
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption.weight(.semibold).monospacedDigit())
                .foregroundStyle(.primary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(value)
    }
}
