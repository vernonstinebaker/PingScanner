import PingScannerKit
import SwiftUI

struct ScanTuningSteppers: View {
    @Bindable var viewModel: ScannerViewModel
    let fullWidth: Bool

    var body: some View {
        if fullWidth {
            VStack(spacing: 8) {
                concurrencyStepper
                timeoutStepper
            }
        } else {
            HStack(spacing: 20) {
                concurrencyStepper
                timeoutStepper
                Spacer(minLength: 0)
            }
        }
    }

    private var concurrencyStepper: some View {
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

    private var timeoutStepper: some View {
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
}
