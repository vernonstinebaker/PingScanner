import PingScannerKit
import SwiftUI

struct SettingsView: View {
    @Bindable var viewModel: ScannerViewModel
    var initialSection: SettingsSection = .general
    var showsDoneButton = false
    var onClose: (() -> Void)?

    @State private var selection: SettingsSection
    @State private var editingPreset: PresetSheetMode?
    @Namespace private var sidebarHighlight

    init(
        viewModel: ScannerViewModel,
        initialSection: SettingsSection = .general,
        showsDoneButton: Bool = false,
        onClose: (() -> Void)? = nil
    ) {
        self.viewModel = viewModel
        self.initialSection = initialSection
        self.showsDoneButton = showsDoneButton
        self.onClose = onClose
        _selection = State(initialValue: initialSection)
    }

    var body: some View {
        #if os(macOS)
            macOSSettingsBody
        #else
            iosSettingsBody
        #endif
    }

    private var macOSSettingsBody: some View {
        HStack(spacing: 0) {
            sidebarColumn
            Rectangle()
                .fill(Color.primary.opacity(0.08))
                .frame(width: 1)
            detailColumn
        }
        .frame(minWidth: 740, minHeight: 500)
        .sheet(item: $editingPreset) { mode in
            presetSheet(for: mode)
        }
    }

    private var sidebarColumn: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Settings")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.secondary)
                .padding(.bottom, 14)

            VStack(spacing: 2) {
                ForEach(SettingsSection.allCases) { section in
                    sidebarItem(for: section)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.top, 20)
        .padding(.bottom, 16)
        .padding(.horizontal, 12)
        .frame(width: 210)
        .background(settingsBackground)
    }

    private func sidebarItem(for section: SettingsSection) -> some View {
        Button {
            withAnimation(.easeOut(duration: 0.18)) {
                selection = section
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: section.systemImage)
                    .font(.system(size: 14, weight: .medium))
                    .frame(width: 24)
                Text(section.title)
                    .font(.system(
                        size: 13,
                        weight: selection == section ? .semibold : .regular,
                        design: .rounded
                    ))
                Spacer(minLength: 0)
            }
            .foregroundStyle(selection == section ? Color.accentColor : .primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background {
                if selection == section {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.accentColor.opacity(0.12))
                        .matchedGeometryEffect(id: "settings.selection", in: sidebarHighlight)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("settings.tab.\(section.rawValue)")
    }

    private var detailColumn: some View {
        VStack(alignment: .leading, spacing: 0) {
            SettingsHeader(title: selection.title, description: selection.subtitle)
            ScrollView {
                sectionContent(for: selection)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(settingsBackground)
    }

    private var iosSettingsBody: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Picker("Section", selection: $selection) {
                        ForEach(SettingsSection.allCases) { section in
                            Text(section.title).tag(section)
                        }
                    }
                    .pickerStyle(.segmented)

                    sectionContent(for: selection)
                }
                .padding()
            }
            .background(settingsBackground)
            .navigationTitle("Settings")
            .toolbar {
                if showsDoneButton {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            onClose?()
                        }
                    }
                }
            }
            .sheet(item: $editingPreset) { mode in
                presetSheet(for: mode)
            }
        }
    }

    @ViewBuilder
    private func sectionContent(for section: SettingsSection) -> some View {
        switch section {
        case .general:
            GeneralSettingsSection(viewModel: viewModel)
        case .subnets:
            SubnetsSettingsSection(
                viewModel: viewModel,
                onAdd: { editingPreset = .add },
                onEdit: { editingPreset = .edit($0) }
            )
        case .about:
            AboutSettingsSection()
        }
    }

    private func presetSheet(for mode: PresetSheetMode) -> some View {
        switch mode {
        case .add:
            PresetEditorSheet(existingPreset: nil) { name, cidr, notes in
                try viewModel.addPreset(name: name, cidr: cidr, notes: notes)
            }
        case let .edit(preset):
            PresetEditorSheet(existingPreset: preset) { name, cidr, notes in
                try viewModel.updatePreset(id: preset.id, name: name, cidr: cidr, notes: notes)
            }
        }
    }

    private var settingsBackground: Color {
        #if os(macOS)
            Color(nsColor: .windowBackgroundColor)
        #else
            Color(uiColor: .systemGroupedBackground)
        #endif
    }
}

private enum PresetSheetMode: Identifiable {
    case add
    case edit(ScanPreset)

    var id: String {
        switch self {
        case .add:
            "add"
        case let .edit(preset):
            preset.id.uuidString
        }
    }
}
