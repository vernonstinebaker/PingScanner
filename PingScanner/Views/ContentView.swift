import PingScannerKit
import SwiftUI
#if canImport(AppKit)
    import AppKit
#elseif canImport(UIKit)
    import UIKit
#endif

struct ContentView: View {
    @Bindable var viewModel: ScannerViewModel
    @State private var showSettingsSheet = false
    @State private var settingsInitialSection: SettingsSection = .general
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        rootLayout
            .toolbar {
                toolbarContent
            }
            .sheet(isPresented: $showSettingsSheet) {
                SettingsView(
                    viewModel: viewModel,
                    initialSection: settingsInitialSection,
                    showsDoneButton: true,
                    onClose: { showSettingsSheet = false }
                )
            }
    }

    @ViewBuilder
    private var rootLayout: some View {
        #if os(macOS)
            NavigationSplitView {
                SidebarView(viewModel: viewModel) {
                    settingsInitialSection = .subnets
                    showSettingsSheet = true
                }
                .navigationSplitViewColumnWidth(min: 190, ideal: 220, max: 280)
            } detail: {
                ScannerWorkspaceView(viewModel: viewModel)
            }
        #else
            if horizontalSizeClass == .regular {
                NavigationSplitView {
                    SidebarView(viewModel: viewModel) {
                        settingsInitialSection = .subnets
                        showSettingsSheet = true
                    }
                } detail: {
                    ScannerWorkspaceView(viewModel: viewModel)
                }
            } else {
                NavigationStack {
                    ScannerWorkspaceView(viewModel: viewModel)
                }
            }
        #endif
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if !viewModel.displayedResults.isEmpty {
            ToolbarItem(placement: .primaryAction) {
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
                    settingsInitialSection = .general
                    showSettingsSheet = true
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                .accessibilityIdentifier("toolbar.settings")
            }
        #endif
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

#Preview("Populated") {
    let model = ScannerViewModel(
        pinger: SyntheticFixtureHostPinger(),
        preferencesStore: ScanPreferencesStore(
            userDefaults: UserDefaults(suiteName: "preview.populated") ?? .standard
        ),
        persistChanges: false
    )
    model.loadSyntheticResults(GoldenFixtures.sampleResults(), scanning: false)
    return ContentView(viewModel: model)
}

#Preview("Empty") {
    ContentView(viewModel: ScannerViewModel(pinger: SyntheticFixtureHostPinger(), persistChanges: false))
}
