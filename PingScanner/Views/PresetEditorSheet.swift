import PingScannerKit
import SwiftUI

struct PresetEditorSheet: View {
    let existingPreset: ScanPreset?
    let onSave: (String, String, String) throws -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var cidr: String
    @State private var notes: String
    @State private var validationError: String?

    init(existingPreset: ScanPreset?, onSave: @escaping (String, String, String) throws -> Void) {
        self.existingPreset = existingPreset
        self.onSave = onSave
        _name = State(initialValue: existingPreset?.name ?? "")
        _cidr = State(initialValue: existingPreset?.cidr ?? "")
        _notes = State(initialValue: existingPreset?.notes ?? "")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text(existingPreset == nil ? "Add Subnet Preset" : "Edit Subnet Preset")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                Text("Save a frequently scanned IPv4 CIDR block for quick access.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 12) {
                field(label: "Name") {
                    StyledSettingsTextField(text: $name, placeholder: "e.g. Core Segment")
                        .accessibilityIdentifier("preset.nameField")
                }

                field(label: "CIDR Block") {
                    StyledSettingsTextField(text: $cidr, placeholder: "e.g. 192.0.2.0/24")
                        .font(.body.monospaced())
                    #if os(iOS)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.numbersAndPunctuation)
                    #endif
                        .accessibilityIdentifier("preset.cidrField")
                }

                field(label: "Notes (Optional)") {
                    StyledSettingsTextField(text: $notes, placeholder: "Short description")
                        .accessibilityIdentifier("preset.notesField")
                }
            }

            if let validationError {
                Text(validationError)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .accessibilityIdentifier("preset.validationError")
            }

            HStack {
                Spacer()
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(SettingsButtonStyle(isPrimary: false))
                .keyboardShortcut(.cancelAction)

                Button(existingPreset == nil ? "Add Subnet" : "Save Changes") {
                    save()
                }
                .buttonStyle(SettingsButtonStyle(isPrimary: true))
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier("preset.saveButton")
            }
        }
        .padding(22)
        #if os(macOS)
            .frame(minWidth: 360)
        #else
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        #endif
    }

    private func field(label: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            content()
        }
    }

    private func save() {
        do {
            try onSave(name, cidr, notes)
            dismiss()
        } catch {
            validationError = error.localizedDescription
        }
    }
}
