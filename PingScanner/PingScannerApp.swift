import SwiftUI

@main
struct PingScannerApp: App {
    @State private var viewModel = ScannerViewModel.makeFromLaunchArguments()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
                .frame(minWidth: 640, minHeight: 480)
        }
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
