import PingScannerKit
import SwiftUI

struct SidebarView: View {
    @Bindable var viewModel: ScannerViewModel
    let onManagePresets: () -> Void

    var body: some View {
        List {
            Section("Status Filters") {
                ForEach(ScanStatusFilter.allCases) { filter in
                    Button {
                        viewModel.statusFilter = filter
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: iconName(for: filter))
                                .foregroundStyle(iconColor(for: filter))
                                .frame(width: 18)
                                .accessibilityHidden(true)
                            Text(filter.label)
                                .foregroundStyle(.primary)
                            Spacer()
                            Text(count(for: filter).formatted())
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(
                        viewModel.statusFilter == filter
                            ? Color.accentColor.opacity(0.14)
                            : Color.clear
                    )
                    .accessibilityLabel("\(filter.label), \(count(for: filter)) hosts")
                }
            }

            Section("Saved Subnets") {
                if viewModel.presets.isEmpty {
                    Text("No saved subnets")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.presets) { preset in
                        Button {
                            viewModel.applyPreset(preset)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(preset.name)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                Text(preset.cidr)
                                    .font(.caption.monospaced())
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }

                Button(action: onManagePresets) {
                    Label("Manage Subnets…", systemImage: "slider.horizontal.3")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.accentColor)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("sidebar.manageSubnets")
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("Ping Scanner")
    }

    private func count(for filter: ScanStatusFilter) -> Int {
        switch filter {
        case .all:
            viewModel.summary.totalCount
        case .active:
            viewModel.summary.activeCount
        case .unreachable:
            viewModel.summary.unreachableCount
        case .issues:
            viewModel.summary.issuesCount
        }
    }

    private func iconName(for filter: ScanStatusFilter) -> String {
        switch filter {
        case .all:
            "list.bullet"
        case .active:
            "checkmark.circle.fill"
        case .unreachable:
            "minus.circle"
        case .issues:
            "exclamationmark.triangle.fill"
        }
    }

    private func iconColor(for filter: ScanStatusFilter) -> Color {
        switch filter {
        case .all:
            .accentColor
        case .active:
            .green
        case .unreachable:
            .orange
        case .issues:
            .red
        }
    }
}
