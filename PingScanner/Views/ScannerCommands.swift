import SwiftUI

struct ScannerCommands: Commands {
    @Bindable var viewModel: ScannerViewModel

    var body: some Commands {
        CommandMenu("Scan") {
            Button(viewModel.isScanning ? "Cancel Scan" : "Start Scan") {
                if viewModel.isScanning {
                    viewModel.cancelScan()
                } else {
                    viewModel.startScan()
                }
            }
            .keyboardShortcut("r", modifiers: .command)

            if viewModel.isScanning {
                Button("Stop Immediately") {
                    viewModel.cancelScan()
                }
                .keyboardShortcut(".", modifiers: .command)
            }

            Divider()

            Button("Detect Local Subnet") {
                viewModel.detectLocalSubnet()
            }
            .keyboardShortcut("d", modifiers: [.command, .shift])

            Button("Clear Results") {
                viewModel.clearResults()
            }
            .keyboardShortcut("k", modifiers: .command)
            .disabled(viewModel.results.isEmpty && !viewModel.isScanning)
        }
    }
}
