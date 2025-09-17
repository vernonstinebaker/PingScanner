import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: ScannerViewModel
    @FocusState private var isTextFieldFocused: Bool
    @State private var showNoResponseHosts: Bool = true

    // Detect iPhone at runtime (only available on iOS)
    private var isiPhone: Bool {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .phone
        #else
        return false
        #endif
    }

    var body: some View {
        NavigationStack {
            // Center and cap width when running on iPhone so the UI doesn't expand off-screen
            Group {
                if isiPhone {
                    HStack {
                        Spacer()
                        mainContent()
                            .frame(maxWidth: 420)
                        Spacer()
                    }
                } else {
                    mainContent()
                }
            }
            .navigationTitle("Ping Scanner")
        }
        .onAppear {
            isTextFieldFocused = true
        }
    }

    @ViewBuilder
    private func mainContent() -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                GroupBox("Scan Settings") {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            TextField("CIDR (e.g. 192.168.1.0/24)", text: $viewModel.cidrInput)
                                .textFieldStyle(.roundedBorder)
                                .focused($isTextFieldFocused)
                                .frame(minWidth: 0, maxWidth: .infinity)

                            Button(action: toggleScan) {
                                Label(viewModel.isScanning ? "Cancel" : "Scan", systemImage: viewModel.isScanning ? "stop.circle" : "play.circle")
                                    .labelStyle(.titleAndIcon)
                            }
                            .buttonStyle(.borderedProminent)
                            .fixedSize()
                        }

                        // Stack steppers vertically on phones, horizontally otherwise
                        if isiPhone {
                            VStack(alignment: .leading, spacing: 8) {
                                Stepper(value: $viewModel.maxConcurrentPings, in: 1...64) {
                                    Text("Concurrency: \(viewModel.maxConcurrentPings)")
                                }

                                Stepper(value: Binding(
                                    get: { Int(viewModel.timeout * 10) },
                                    set: { viewModel.timeout = Double($0) / 10 }
                                ), in: 5...50) {
                                    Text(String(format: "Timeout: %.1f s", viewModel.timeout))
                                }
                                .fixedSize()
                            }
                        } else {
                            HStack(spacing: 20) {
                                Stepper(value: $viewModel.maxConcurrentPings, in: 1...64) {
                                    Text("Concurrency: \(viewModel.maxConcurrentPings)")
                                }
                                Stepper(value: Binding(
                                    get: { Int(viewModel.timeout * 10) },
                                    set: { viewModel.timeout = Double($0) / 10 }
                                ), in: 5...50) {
                                    Text(String(format: "Timeout: %.1f s", viewModel.timeout))
                                }
                                .fixedSize()
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                if let message = viewModel.errorMessage {
                    Text(message)
                        .foregroundColor(.red)
                }

                if viewModel.isScanning {
                    ProgressView(value: viewModel.progress) {
                        Text("Scanning \(viewModel.completedCount) / \(viewModel.totalCount) hosts…")
                    }
                }

                Toggle(isOn: $showNoResponseHosts) {
                    Text("Show 'No response' hosts")
                }
                .toggleStyle(.switch)
                .padding(.vertical, 4)

                // Filter the results based on the toggle
                let displayedResults = viewModel.results.filter { result in
                    if !showNoResponseHosts {
                        if case .unreachable = result.status {
                            return false
                        }
                    }
                    return true
                }

                List(displayedResults) { result in
                    HostResultRow(result: result)
                }
                .listStyle(.plain)
                .frame(minHeight: 200)
            }
            .padding()
        }
    }

    private func toggleScan() {
        if viewModel.isScanning {
            viewModel.cancelScan()
        } else {
            viewModel.startScan()
        }
    }
}

private struct HostResultRow: View {
    let result: HostScanResult

    var body: some View {
        HStack {
            Image(systemName: result.status.systemImageName)
                .foregroundStyle(color(for: result.status))
            Text(result.address)
                .font(.system(.body, design: .monospaced))
            Spacer()
            Text(result.status.displayText)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(.vertical, 4)
    }

    private func color(for status: HostStatus) -> Color {
        switch status {
        case .pending:
            return .secondary
        case .reachable:
            return .green
        case .unreachable:
            return .orange
        case .error:
            return .red
        case .cancelled:
            return .gray
        }
    }
}

#Preview {
    ContentView(viewModel: ScannerViewModel())
}
