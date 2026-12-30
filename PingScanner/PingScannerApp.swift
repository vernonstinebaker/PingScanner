import SwiftUI

@main
struct PingScannerApp: App {
    @State private var viewModel = ScannerViewModel.makeFromLaunchArguments()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
            #if os(macOS)
                .frame(minWidth: 720, minHeight: 500)
            #endif
        }
        #if os(macOS)
        .defaultSize(width: 1020, height: 680)
        #endif
        .commands {
            ScannerCommands(viewModel: viewModel)
        }

        #if os(macOS)
            Settings {
                SettingsView(viewModel: viewModel)
            }
        #endif
    }
}
