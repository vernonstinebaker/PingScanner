import PingScannerKit
import SwiftUI

struct EmptyScannerState: View {
    let hasResults: Bool
    let presets: [ScanPreset]
    let onSelectPreset: (ScanPreset) -> Void
    let onResetFilters: () -> Void
    let onManagePresets: () -> Void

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
                            .stroke(Color.accentColor.opacity(0.24), lineWidth: 1.5)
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
                Text("Enter an IPv4 CIDR block above or pick a saved subnet below to discover active hosts.")
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
            } actions: {
                VStack(spacing: 10) {
                    if !presets.isEmpty {
                        VStack(spacing: 8) {
                            ForEach(presets.prefix(3)) { preset in
                                Button {
                                    onSelectPreset(preset)
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: "network")
                                            .foregroundStyle(Color.accentColor)
                                            .accessibilityHidden(true)
                                        Text(preset.name)
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(.primary)
                                        Spacer(minLength: 8)
                                        Text(preset.cidr)
                                            .font(.caption.monospaced())
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .frame(maxWidth: 320)
                                    .background {
                                        InputSurface(cornerRadius: 10)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Button(action: onManagePresets) {
                        Label("Manage Saved Subnets", systemImage: "slider.horizontal.3")
                            .font(.caption.weight(.medium))
                    }
                    .buttonStyle(.borderless)
                    .padding(.top, 4)
                    .accessibilityIdentifier("empty.managePresets")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
