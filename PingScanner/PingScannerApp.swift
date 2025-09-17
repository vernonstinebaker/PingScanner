import SwiftUI

@main
struct PingScannerApp: App {
    @StateObject private var viewModel = ScannerViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
                .frame(minWidth: 640, minHeight: 480)
                .onAppear {
                    #if DEBUG && os(macOS)
                    // Auto-start a scan on macOS debug builds so we capture PingService runtime logs for diagnosis.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        if !viewModel.isScanning {
                            viewModel.startScan()
                        }
                    }
                    #endif
                }
        }
    }
}
