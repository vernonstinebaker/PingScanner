import PingScannerKit
import SwiftUI

struct HostResultRow: View {
    let result: HostScanResult
    let isScanning: Bool
    let onCopyAddress: () -> Void
    let onRescan: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            if isScanning, result.status.isPending {
                ProgressView()
                    .controlSize(.small)
                    .frame(width: 22)
                    .accessibilityHidden(true)
            } else {
                Image(systemName: result.status.systemImageName)
                    .font(.body.weight(.medium))
                    .foregroundStyle(statusColor)
                    .frame(width: 22)
                    .accessibilityHidden(true)
            }

            Text(result.address)
                .font(.body.monospaced())
                .foregroundStyle(.primary)
                .textSelection(.enabled)

            Spacer(minLength: 8)

            statusBadge
        }
        .padding(.vertical, 5)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(result.address)
        .accessibilityValue(result.status.displayText)
        .contextMenu {
            Button("Copy IP Address", systemImage: "doc.on.doc", action: onCopyAddress)
            Button("Rescan Host", systemImage: "arrow.clockwise", action: onRescan)
                .disabled(isScanning)
        }
        #if os(iOS)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button("Rescan", systemImage: "arrow.clockwise", action: onRescan)
                .tint(.accentColor)
                .disabled(isScanning)
        }
        #endif
    }

    private var statusBadge: some View {
        HStack(spacing: 8) {
            if let latency = result.latency, result.status.isReachable {
                LatencySignalBars(latency: latency)
            }

            Text(result.status.displayText)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(badgeForeground)
                .lineLimit(1)
                .padding(.horizontal, 9)
                .padding(.vertical, 3)
                .background {
                    Capsule()
                        .fill(badgeTint.opacity(result.status.isPending ? 0.08 : 0.13))
                }
        }
    }

    private var badgeTint: Color {
        if case let .reachable(latency) = result.status {
            let ms = latency * 1000
            if ms < 15 { return .green }
            if ms < 50 { return .teal }
            return .orange
        }
        return statusColor
    }

    private var badgeForeground: Color {
        switch result.status {
        case .reachable:
            badgeTint
        case .error:
            statusColor
        case .unreachable, .pending, .cancelled:
            .secondary
        }
    }

    private var statusColor: Color {
        switch result.status {
        case .pending:
            .secondary
        case .reachable:
            .green
        case .unreachable:
            .orange
        case .error:
            .red
        case .cancelled:
            .secondary
        }
    }
}
