import PingScannerKit
import SwiftUI
#if canImport(AppKit)
    import AppKit
#elseif canImport(UIKit)
    import UIKit
#endif

struct ScannerWorkspaceView: View {
    @Bindable var viewModel: ScannerViewModel
    @FocusState private var isCIDRFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                ScanControlHeader(
                    viewModel: viewModel,
                    isCIDRFocused: $isCIDRFocused,
                    onToggleScan: toggleScan
                )

                if !viewModel.results.isEmpty {
                    ResultsToolbarStrip(viewModel: viewModel)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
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
        .navigationTitle("Ping Scanner")
    }

    @ViewBuilder
    private var resultsContent: some View {
        if viewModel.displayedResults.isEmpty {
            EmptyScannerState(
                hasResults: !viewModel.results.isEmpty,
                presets: viewModel.presets,
                onScan: toggleScan,
                onDetectSubnet: viewModel.detectLocalSubnet,
                onSelectPreset: { preset in
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                        viewModel.applyPreset(preset)
                    }
                },
                onResetFilters: {
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                        viewModel.resetFilters()
                    }
                }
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
                .contentMargins(.top, 4, for: .scrollContent)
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
