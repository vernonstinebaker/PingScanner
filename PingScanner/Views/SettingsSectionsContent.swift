import PingScannerKit
import SwiftUI

struct GeneralSettingsSection: View {
    @Bindable var viewModel: ScannerViewModel

    var body: some View {
        SettingsSectionCard(
            label: "SCAN DEFAULTS",
            description: "Changes are saved automatically and reused on the next launch."
        ) {
            VStack(alignment: .leading, spacing: 14) {
                Stepper(value: $viewModel.maxConcurrentPings, in: ScanConfiguration.concurrencyRange) {
                    HStack {
                        Text("Concurrency")
                        Spacer()
                        Text(viewModel.maxConcurrentPings.formatted())
                            .font(.body.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }

                SettingsDivider()

                Stepper(value: $viewModel.timeoutTenths, in: ScanConfiguration.timeoutTenthsRange) {
                    HStack {
                        Text("Ping Timeout")
                        Spacer()
                        Text(timeoutLabel)
                            .font(.body.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }

                SettingsDivider()

                Toggle("Show “No response” hosts by default", isOn: $viewModel.showNoResponseHosts)

                SettingsDivider()

                Picker("Default Sort Order", selection: $viewModel.sortOrder) {
                    ForEach(ScanSortOrder.allCases) { order in
                        Text(order.label).tag(order)
                    }
                }
            }
        }
    }

    private var timeoutLabel: String {
        String(format: "%.1f s", locale: Locale(identifier: "en_US_POSIX"), viewModel.timeout)
    }
}

struct SubnetsSettingsSection: View {
    @Bindable var viewModel: ScannerViewModel
    let onAdd: () -> Void
    let onEdit: (ScanPreset) -> Void

    var body: some View {
        SettingsSubsection(label: "CONFIGURED SUBNETS") {
            VStack(alignment: .leading, spacing: 12) {
                if viewModel.presets.isEmpty {
                    SettingsEmptyState(
                        title: "No Saved Subnets",
                        subtitle: "Add reusable IPv4 CIDR blocks to switch targets with one click.",
                        systemImage: "network"
                    )
                } else {
                    VStack(spacing: 8) {
                        ForEach(viewModel.presets) { preset in
                            presetRow(preset)
                        }
                    }
                }

                Button(action: onAdd) {
                    Label("Add Subnet", systemImage: "plus")
                }
                .buttonStyle(SettingsButtonStyle(isPrimary: true))
                .accessibilityIdentifier("settings.addSubnet")
            }
        }
    }

    private func presetRow(_ preset: ScanPreset) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "network")
                .foregroundStyle(Color.accentColor)
                .frame(width: 24)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(preset.name)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                    TagBadge(text: "CIDR")
                }
                Text(preset.cidr)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
                if !preset.notes.isEmpty {
                    Text(preset.notes)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }

            Spacer(minLength: 8)

            Button {
                onEdit(preset)
            } label: {
                Image(systemName: "pencil")
                    .font(.system(size: 12, weight: .medium))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .help("Edit preset")
            .accessibilityLabel("Edit \(preset.name)")

            Button(role: .destructive) {
                viewModel.deletePreset(id: preset.id)
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 12, weight: .medium))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .help("Delete preset")
            .accessibilityLabel("Delete \(preset.name)")
        }
        .padding(12)
        .background {
            InputSurface(cornerRadius: 12)
        }
    }
}

struct AboutSettingsSection: View {
    private let versionInfo = BuildVersionInfo()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SettingsSectionCard(label: "APPLICATION") {
                HStack(spacing: 14) {
                    Image(systemName: "dot.radiowaves.left.and.right")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                        .frame(width: 52, height: 52)
                        .background {
                            InputSurface(cornerRadius: 12)
                        }
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("PingScanner")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                        Text(versionInfo.formattedSummary)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                            .accessibilityIdentifier("about.version")
                    }

                    Spacer()
                }
            }

            SettingsSectionCard(label: "PLATFORM NOTES") {
                VStack(alignment: .leading, spacing: 8) {
                    Text(
                        "On macOS, PingScanner runs outside the App Sandbox so ICMP echo "
                            + "requests can open raw sockets via SimplePingKit."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    Text(
                        "On iOS and iPadOS, allow the Local Network permission prompt when "
                            + "scanning subnets on your Wi-Fi network."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }

            SettingsSectionCard(label: "LICENSE") {
                Text("MIT License — Copyright (c) 2026 Vernon Stinebaker.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
