import PingScannerKit
import SwiftUI

struct ResultsToolbarStrip: View {
    @Bindable var viewModel: ScannerViewModel
    var showsStatusPicker = true
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        if horizontalSizeClass == .compact {
            HStack(spacing: 8) {
                if showsStatusPicker {
                    filterPicker
                }
                sortMenu
            }
        } else {
            HStack(spacing: 12) {
                if showsStatusPicker {
                    filterPicker
                } else {
                    Text(viewModel.statusFilter.label)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                }
                Spacer(minLength: 8)
                noResponseToggle
                sortMenu
                countLabel
            }
        }
    }

    private var filterPicker: some View {
        Picker("Status Filter", selection: $viewModel.statusFilter) {
            ForEach(ScanStatusFilter.allCases) { filter in
                Text(filter.label).tag(filter)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .frame(maxWidth: 420)
        .accessibilityLabel("Filter hosts by status")
        .accessibilityIdentifier("results.statusFilter")
    }

    private var noResponseToggle: some View {
        Toggle("Show no response", isOn: $viewModel.showNoResponseHosts)
            .toggleStyle(.switch)
        #if os(macOS)
            .controlSize(.small)
        #endif
            .font(.subheadline)
            .fixedSize()
            .accessibilityLabel("Show hosts with no response")
            .accessibilityIdentifier("results.noResponseToggle")
    }

    private var sortMenu: some View {
        Menu {
            Picker("Sort Order", selection: $viewModel.sortOrder) {
                ForEach(ScanSortOrder.allCases) { order in
                    Text(order.label).tag(order)
                }
            }
            if horizontalSizeClass == .compact {
                Divider()
                Toggle("Show “No response”", isOn: $viewModel.showNoResponseHosts)
            }
        } label: {
            if horizontalSizeClass == .compact {
                Image(systemName: "arrow.up.arrow.down")
                    .font(.caption.weight(.semibold))
                    .frame(width: 28, height: 28)
                    .background {
                        Circle()
                            .fill(Color.primary.opacity(0.06))
                    }
            } else {
                Label(viewModel.sortOrder.label, systemImage: "arrow.up.arrow.down")
                    .font(.caption.weight(.medium))
            }
        }
        .fixedSize()
        .accessibilityLabel("Sort and filter options")
        .accessibilityIdentifier("results.sortMenu")
    }

    private var countLabel: some View {
        Text("\(viewModel.displayedResults.count) shown")
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
            .fixedSize()
    }
}
