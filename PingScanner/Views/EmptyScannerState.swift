import PingScannerKit
import SwiftUI

struct EmptyScannerState: View {
    let hasResults: Bool
    let presets: [ScanPreset]
    let onScan: () -> Void
    let onDetectSubnet: () -> Void
    let onSelectPreset: (ScanPreset) -> Void
    let onResetFilters: () -> Void

    var body: some View {
        if hasResults {
            ContentUnavailableView {
                Label("No Matching Hosts", systemImage: "line.3.horizontal.decrease.circle")
            } description: {
                Text("Adjust the status filter, search text, or show non-responding hosts.")
            } actions: {
                Button("Clear Filters", action: onResetFilters)
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("empty.clearFilters")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ContentUnavailableView {
                Label("Ready to Scan", systemImage: "dot.radiowaves.left.and.right")
            } description: {
                Text("Enter an IPv4 CIDR subnet or detect your local network to discover active hosts.")
            } actions: {
                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Button(action: onScan) {
                            Label("Start Scan", systemImage: "play.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("empty.startScan")

                        Button(action: onDetectSubnet) {
                            Label("Detect Subnet", systemImage: "location.circle")
                        }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("empty.detectSubnet")
                    }

                    if !presets.isEmpty {
                        presetChips
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var presetChips: some View {
        HStack(spacing: 8) {
            ForEach(presets.prefix(3)) { preset in
                Button {
                    onSelectPreset(preset)
                } label: {
                    Text(preset.cidr)
                        .font(.caption.monospaced())
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
    }
}
