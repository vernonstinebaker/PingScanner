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
                VStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(Color.accentColor.opacity(0.10))
                            .frame(width: 78, height: 78)
                        Circle()
                            .stroke(Color.accentColor.opacity(0.22), lineWidth: 1.5)
                            .frame(width: 78, height: 78)
                        Image(systemName: "dot.radiowaves.left.and.right")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundStyle(Color.accentColor)
                    }
                    .accessibilityHidden(true)

                    Text("Ready to Scan")
                        .font(.title2.weight(.semibold))
                }
            } description: {
                Text("Enter an IPv4 CIDR subnet or detect your local network to discover active hosts.")
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
            } actions: {
                VStack(spacing: 14) {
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
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var presetChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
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
            .padding(.horizontal, 4)
        }
    }
}
