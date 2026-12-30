import PingScannerKit
import SwiftUI

struct ScanControlHeader: View {
    @Bindable var viewModel: ScannerViewModel
    let isCIDRFocused: FocusState<Bool>.Binding
    let onToggleScan: () -> Void
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if horizontalSizeClass == .compact {
                compactActionRows
            } else {
                regularActionRow
            }
            tuningControls
            banners
            if viewModel.isScanning {
                scanProgressBar
            }
        }
        .padding(14)
        .background {
            InputSurface(cornerRadius: 14)
        }
    }

    private var regularActionRow: some View {
        HStack(spacing: 10) {
            cidrTextField
            detectButton
            presetsMenu
            scanButton
        }
    }

    private var compactActionRows: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                cidrTextField
                detectButton
                presetsMenu
            }
            Button(action: onToggleScan) {
                Label(
                    viewModel.isScanning ? "Cancel Scan" : "Scan Subnet",
                    systemImage: viewModel.isScanning ? "stop.fill" : "play.fill"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(viewModel.isScanning ? .orange : .accentColor)
            .controlSize(.large)
            .accessibilityIdentifier("scanner.scanButton")
        }
    }

    private var cidrTextField: some View {
        TextField("CIDR (e.g. 192.0.2.0/24)", text: $viewModel.cidrInput)
            .textFieldStyle(.roundedBorder)
            .font(.body.monospaced())
            .focused(isCIDRFocused)
            .submitLabel(.go)
            .onSubmit {
                if !viewModel.isScanning { onToggleScan() }
            }
        #if os(iOS)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .keyboardType(.numbersAndPunctuation)
        #endif
            .accessibilityIdentifier("scanner.cidrField")
            .accessibilityLabel("CIDR Subnet")
    }

    private var detectButton: some View {
        Button(action: viewModel.detectLocalSubnet) {
            Image(systemName: "location.circle")
                .font(.body.weight(.medium))
        }
        .buttonStyle(.bordered)
        .help("Detect active local IPv4 subnet")
        .accessibilityLabel("Detect Local Subnet")
        .accessibilityIdentifier("scanner.detectSubnet")
    }

    @ViewBuilder
    private var presetsMenu: some View {
        if !viewModel.presets.isEmpty {
            Menu {
                ForEach(viewModel.presets) { preset in
                    Button {
                        viewModel.applyPreset(preset)
                    } label: {
                        Text("\(preset.name) — \(preset.cidr)")
                    }
                }
            } label: {
                Image(systemName: "bookmark")
            }
            .buttonStyle(.bordered)
            .help("Load saved subnet preset")
            .accessibilityLabel("Saved Subnet Presets")
            .accessibilityIdentifier("scanner.presetsMenu")
        }
    }

    private var scanButton: some View {
        Button(action: onToggleScan) {
            Label(
                viewModel.isScanning ? "Cancel" : "Scan",
                systemImage: viewModel.isScanning ? "stop.fill" : "play.fill"
            )
        }
        .buttonStyle(.borderedProminent)
        .tint(viewModel.isScanning ? .orange : .accentColor)
        .fixedSize()
        .accessibilityIdentifier("scanner.scanButton")
    }

    private var tuningControls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20) {
                concurrencyStepper(fullWidth: false)
                timeoutStepper(fullWidth: false)
                Spacer(minLength: 0)
            }
            VStack(spacing: 8) {
                concurrencyStepper(fullWidth: true)
                timeoutStepper(fullWidth: true)
            }
        }
    }

    private func concurrencyStepper(fullWidth: Bool) -> some View {
        Stepper(value: $viewModel.maxConcurrentPings, in: ScanConfiguration.concurrencyRange) {
            HStack(spacing: 6) {
                Text("Concurrency")
                    .foregroundStyle(.secondary)
                if fullWidth { Spacer(minLength: 4) }
                Text(viewModel.maxConcurrentPings.formatted())
                    .fontWeight(.semibold)
                    .monospacedDigit()
            }
            .font(.subheadline)
        }
        .frame(maxWidth: fullWidth ? .infinity : nil)
        .fixedSize(horizontal: !fullWidth, vertical: false)
        .accessibilityIdentifier("scanner.concurrencyStepper")
    }

    private func timeoutStepper(fullWidth: Bool) -> some View {
        Stepper(value: $viewModel.timeoutTenths, in: ScanConfiguration.timeoutTenthsRange) {
            HStack(spacing: 6) {
                Text("Timeout")
                    .foregroundStyle(.secondary)
                if fullWidth { Spacer(minLength: 4) }
                Text(timeoutLabel)
                    .fontWeight(.semibold)
                    .monospacedDigit()
            }
            .font(.subheadline)
        }
        .frame(maxWidth: fullWidth ? .infinity : nil)
        .fixedSize(horizontal: !fullWidth, vertical: false)
        .accessibilityIdentifier("scanner.timeoutStepper")
    }

    private var timeoutLabel: String {
        String(format: "%.1f s", locale: Locale(identifier: "en_US_POSIX"), viewModel.timeout)
    }

    @ViewBuilder
    private var banners: some View {
        if let message = viewModel.errorMessage {
            StatusBannerRow(
                text: message,
                symbol: "exclamationmark.triangle.fill",
                color: .red,
                onDismiss: viewModel.dismissBanner
            )
            .accessibilityIdentifier("scanner.errorBanner")
        } else if let info = viewModel.infoMessage {
            StatusBannerRow(
                text: info,
                symbol: "info.circle.fill",
                color: .accentColor,
                onDismiss: viewModel.dismissBanner
            )
            .accessibilityIdentifier("scanner.infoBanner")
        }
    }

    private var scanProgressBar: some View {
        ProgressView(value: viewModel.summary.progress) {
            HStack {
                Text("Scanning hosts…")
                    .font(.caption.weight(.medium))
                Spacer()
                Text("\(viewModel.summary.completedCount) / \(viewModel.summary.totalCount)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .tint(.accentColor)
        .accessibilityIdentifier("scanner.progressView")
    }
}
