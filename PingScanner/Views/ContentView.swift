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
                workspace
            }
        #else
            if horizontalSizeClass == .regular {
                NavigationSplitView {
                    SidebarView(viewModel: viewModel) {
                        settingsInitialSection = .subnets
                        showSettingsSheet = true
                    }
                } detail: {
                    workspace
                }
            } else {
                NavigationStack {
                    workspace
                }
            }
        #endif
    }

    private var workspace: some View {
        ScannerWorkspaceView(
            viewModel: viewModel,
            onOpenSettings: { section in
                settingsInitialSection = section
                showSettingsSheet = true
            }
        )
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
