import PingScannerKit
import SwiftUI
#if canImport(AppKit)
    import AppKit
#elseif canImport(UIKit)
    import UIKit
#endif

struct ScannerWorkspaceView: View {
    @Bindable var viewModel: ScannerViewModel
    let onOpenSettings: (SettingsSection) -> Void

    @FocusState private var isCIDRFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                ScanControlHeader(
                    viewModel: viewModel,
                    isCIDRFocused: $isCIDRFocused,
                    onToggleScan: toggleScan
                )

                if !viewModel.results.isEmpty {
                    ResultsToolbarStrip(
                        viewModel: viewModel,
                        showsStatusPicker: horizontalSizeClass != .regular
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 10)

            Divider()

            resultsContent
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !viewModel.results.isEmpty {
                SummaryFooterBar(
                    summary: viewModel.summary,
                    isScanning: viewModel.isScanning
                )
            }
        }
        .modifier(ConditionalSearchableModifier(isEnabled: !viewModel.results.isEmpty, text: $viewModel.searchQuery))
        .navigationTitle(workspaceTitle)
        #if os(iOS)
            .navigationBarTitleDisplayMode(horizontalSizeClass == .compact ? .inline : .automatic)
        #endif
            .toolbar {
                toolbarContent
            }
    }

    private var workspaceTitle: String {
        if horizontalSizeClass == .regular {
            return viewModel.results.isEmpty ? "Network Scanner" : viewModel.cidrInput
        }
        return "Ping Scanner"
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if !viewModel.displayedResults.isEmpty {
            ToolbarItem(placement: .primaryAction) {
                exportMenu
            }
            ToolbarItem(placement: .automatic) {
                Button {
                    viewModel.clearResults()
                } label: {
                    Label("Clear", systemImage: "trash")
                }
                .help("Clear scan results")
                .accessibilityIdentifier("toolbar.clear")
            }
        }

        #if !os(macOS)
            ToolbarItem(placement: .automatic) {
                Button {
                    onOpenSettings(.general)
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                .accessibilityIdentifier("toolbar.settings")
            }
        #endif
    }

    private var exportMenu: some View {
        Menu {
            ShareLink(item: viewModel.csvExportString()) {
                Label("Share CSV", systemImage: "square.and.arrow.up")
            }
            Button("Copy CSV", systemImage: "doc.on.doc") {
                copyToPasteboard(viewModel.csvExportString())
                viewModel.infoMessage = "Copied \(viewModel.displayedResults.count) rows as CSV."
            }
            Button("Copy JSON", systemImage: "curlybraces") {
                if
                    let data = try? viewModel.jsonExportData(),
                    let text = String(data: data, encoding: .utf8)
                {
                    copyToPasteboard(text)
                    viewModel.infoMessage = "Copied \(viewModel.displayedResults.count) rows as JSON."
                }
            }
        } label: {
            Label("Export", systemImage: "square.and.arrow.up")
        }
        .accessibilityIdentifier("toolbar.export")
    }

    @ViewBuilder
    private var resultsContent: some View {
        if viewModel.displayedResults.isEmpty {
            EmptyScannerState(
                hasResults: !viewModel.results.isEmpty,
                presets: viewModel.presets,
                onSelectPreset: { preset in
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                        viewModel.applyPreset(preset)
                    }
                },
                onResetFilters: {
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                        viewModel.resetFilters()
                    }
                },
                onManagePresets: { onOpenSettings(.subnets) }
            )
            .padding()
        } else {
            List(viewModel.displayedResults, selection: $viewModel.selectedResultID) { result in
                HostResultRow(
                    result: result,
                    isScanning: viewModel.isScanning,
                    onCopyAddress: { copyToPasteboard(result.address) },
                    onRescan: { viewModel.rescanHost(address: result.address) }
                )
            }
            .listStyle(.inset)
            #if os(iOS)
                .contentMargins(.top, 2, for: .scrollContent)
            #endif
                .accessibilityIdentifier("results.list")
        }
    }

    private func toggleScan() {
        #if os(iOS)
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        #endif

        if viewModel.isScanning {
            viewModel.cancelScan()
        } else {
            viewModel.startScan()
        }
    }

    private func copyToPasteboard(_ text: String) {
        #if canImport(AppKit)
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
        #elseif canImport(UIKit)
            UIPasteboard.general.string = text
        #endif
    }
}
