import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: ScannerViewModel
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            GroupBox("Scan Settings") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        TextField("CIDR (e.g. 192.168.1.0/24)", text: $viewModel.cidrInput)
                            .textFieldStyle(.roundedBorder)
                            .focused($isTextFieldFocused)

                        Button(action: toggleScan) {
                            Label(viewModel.isScanning ? "Cancel" : "Scan", systemImage: viewModel.isScanning ? "stop.circle" : "play.circle")
                                .labelStyle(.titleAndIcon)
                        }
                        .buttonStyle(.borderedProminent)
                    }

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

            if let message = viewModel.errorMessage {
                Text(message)
                    .foregroundColor(.red)
            }

            if viewModel.isScanning {
                ProgressView(value: viewModel.progress) {
                    Text("Scanning \(viewModel.completedCount) / \(viewModel.totalCount) hosts…")
                }
            }

            List(viewModel.results) { result in
                HostResultRow(result: result)
            }
            .listStyle(.inset)
        }
        .padding()
        .onAppear {
            isTextFieldFocused = true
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
