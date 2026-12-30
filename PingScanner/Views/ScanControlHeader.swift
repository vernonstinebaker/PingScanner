import PingScannerKit
import SwiftUI

struct ScanControlHeader: View {
    @Bindable var viewModel: ScannerViewModel
    let isCIDRFocused: FocusState<Bool>.Binding
    let onToggleScan: () -> Void
    @State private var isTuningExpanded = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if horizontalSizeClass == .compact {
                compactHeader
            } else {
                regularHeader
            }
            banners
            if viewModel.isScanning {
                scanProgressBar
            }
        }
        .padding(12)
        .background {
            InputSurface(cornerRadius: 14)
        }
    }

    private var regularHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                cidrTextField
                detectButton
                presetsMenu
                scanButton(fullWidth: false)
            }
            ScanTuningSteppers(viewModel: viewModel, fullWidth: false)
        }
    }

    private var compactHeader: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                cidrTextField
                detectButton
                presetsMenu
            }
            HStack(spacing: 10) {
                scanButton(fullWidth: true)
                Button {
                    withAnimation(reduceMotion ? nil : .snappy(duration: 0.2)) {
                        isTuningExpanded.toggle()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "slider.horizontal.3")
                        Text("\(viewModel.maxConcurrentPings)× · \(shortTimeoutLabel)")
                            .font(.caption.monospacedDigit().weight(.medium))
                    }
                    .padding(.vertical, 2)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .accessibilityLabel("Scan tuning: \(viewModel.maxConcurrentPings) concurrent, \(timeoutLabel)")
                .accessibilityIdentifier("scanner.tuningToggle")
            }
            if isTuningExpanded {
                ScanTuningSteppers(viewModel: viewModel, fullWidth: true)
                    .padding(.top, 2)
            }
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

    private func scanButton(fullWidth: Bool) -> some View {
        let foreground: Color = viewModel.isScanning
            ? Color.black.opacity(0.88)
            : (colorScheme == .dark ? Color(red: 0.02, green: 0.11, blue: 0.13) : .white)

        return Button(action: onToggleScan) {
            Label(
                viewModel.isScanning ? "Cancel" : "Scan",
                systemImage: viewModel.isScanning ? "stop.fill" : "play.fill"
            )
            .fontWeight(.semibold)
            .foregroundStyle(foreground)
            .frame(maxWidth: fullWidth ? .infinity : nil)
        }
        .buttonStyle(.borderedProminent)
        .tint(viewModel.isScanning ? .orange : .accentColor)
        .controlSize(fullWidth ? .large : .regular)
        .fixedSize(horizontal: !fullWidth, vertical: false)
        .accessibilityIdentifier("scanner.scanButton")
    }

    private var shortTimeoutLabel: String {
        String(format: "%.1fs", locale: Locale(identifier: "en_US_POSIX"), viewModel.timeout)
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
