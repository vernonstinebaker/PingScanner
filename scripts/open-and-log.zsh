import SwiftUI
import OSLog

@main
struct PingScannerApp: App {
    @StateObject private var viewModel = ScannerViewModel()
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "plus.agility.PingScanner", category: "App")

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
                .frame(minWidth: 640, minHeight: 480)
                .onAppear {
                    logger.info("PingScannerApp onAppear (isScanning=\(self.viewModel.isScanning, privacy: .public))")
                    #if DEBUG && os(macOS)
                    // Auto-start a scan on macOS debug builds so we capture PingService runtime logs for diagnosis.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        if !viewModel.isScanning {
                            logger.info("Auto-starting scan for diagnosis")
                            viewModel.startScan()
                        } else {
                            logger.info("Scan already running")
                        }
                    }
                    #endif
                }
        }
    }
}
