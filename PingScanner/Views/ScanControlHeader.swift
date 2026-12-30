import PingScannerKit
import SwiftUI

struct ScanControlHeader: View {
    @Bindable var viewModel: ScannerViewModel
    let isCIDRFocused: FocusState<Bool>.Binding
    let onToggleScan: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            cidrActionRow
            tuningControls
            banners
            if viewModel.isScanning {
                scanProgressBar
            }
        }
        .padding(16)
        .background {
            InputSurface(cornerRadius: 14)
        }
    }

    private var cidrActionRow: some View {
        HStack(spacing: 10) {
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

            Button(action: viewModel.detectLocalSubnet) {
                Image(systemName: "location.circle")
                    .font(.body.weight(.medium))
            }
            .buttonStyle(.bordered)
            .help("Detect active local IPv4 subnet")
            .accessibilityLabel("Detect Local Subnet")
            .accessibilityIdentifier("scanner.detectSubnet")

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
                .menuStyle(.borderlessButton)
                .frame(width: 28, height: 28)
                .help("Load saved subnet preset")
                .accessibilityLabel("Saved Subnet Presets")
                .accessibilityIdentifier("scanner.presetsMenu")
            }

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
    }

    private var tuningControls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20) {
                concurrencyStepper
                timeoutStepper
                Spacer(minLength: 0)
            }
            VStack(alignment: .leading, spacing: 8) {
                concurrencyStepper
                timeoutStepper
            }
        }
    }

    private var concurrencyStepper: some View {
        Stepper(value: $viewModel.maxConcurrentPings, in: ScanConfiguration.concurrencyRange) {
            HStack(spacing: 6) {
                Text("Concurrency")
                    .foregroundStyle(.secondary)
                Text(viewModel.maxConcurrentPings.formatted())
                    .fontWeight(.semibold)
                    .monospacedDigit()
            }
            .font(.subheadline)
        }
        .fixedSize()
        .accessibilityIdentifier("scanner.concurrencyStepper")
    }

    private var timeoutStepper: some View {
        Stepper(value: $viewModel.timeoutTenths, in: ScanConfiguration.timeoutTenthsRange) {
            HStack(spacing: 6) {
                Text("Timeout")
                    .foregroundStyle(.secondary)
                Text(timeoutLabel)
                    .fontWeight(.semibold)
                    .monospacedDigit()
            }
            .font(.subheadline)
        }
        .fixedSize()
        .accessibilityIdentifier("scanner.timeoutStepper")
    }

    private var timeoutLabel: String {
        String(format: "%.1f s", locale: Locale(identifier: "en_US_POSIX"), viewModel.timeout)
    }

    @ViewBuilder
    private var banners: some View {
        if let message = viewModel.errorMessage {
            bannerRow(text: message, symbol: "exclamationmark.triangle.fill", color: .red)
                .accessibilityIdentifier("scanner.errorBanner")
        } else if let info = viewModel.infoMessage {
            bannerRow(text: info, symbol: "info.circle.fill", color: .accentColor)
                .accessibilityIdentifier("scanner.infoBanner")
        }
    }

    private func bannerRow(text: String, symbol: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .foregroundStyle(color)
                .accessibilityHidden(true)
            Text(text)
                .font(.caption)
                .foregroundStyle(.primary)
            Spacer(minLength: 4)
            Button {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.15)) {
                    viewModel.dismissBanner()
                }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.tertiary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss message")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(color.opacity(0.10))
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
