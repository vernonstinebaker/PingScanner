import Foundation
import PingScannerKit

extension ScannerViewModel {
    static func makeFromLaunchArguments(
        _ arguments: [String] = ProcessInfo.processInfo.arguments
    ) -> ScannerViewModel {
        let isDemo = arguments.contains("--demo-fixtures")
            || arguments.contains("--demo-empty")
            || arguments.contains("--demo-error")
            || arguments.contains("--demo-scanning")

        guard isDemo else {
            return ScannerViewModel()
        }

        let suiteName = "com.pingscanner.demo.\(UUID().uuidString)"
        let demoDefaults = UserDefaults(suiteName: suiteName) ?? .standard
        let store = ScanPreferencesStore(userDefaults: demoDefaults)
        store.savePresets(GoldenFixtures.defaultPresets)

        let model = ScannerViewModel(
            pinger: SyntheticFixtureHostPinger(),
            preferencesStore: store,
            subnetDetector: {
                DetectedSubnet(interfaceName: "en0", cidr: GoldenFixtures.sampleCIDR, wasClamped: false)
            },
            persistChanges: false
        )
        model.cidrInput = GoldenFixtures.sampleCIDR

        if arguments.contains("--demo-error") {
            model.cidrInput = "192.0.2.0/8"
            model.startScan()
        } else if arguments.contains("--demo-scanning") {
            model.loadSyntheticResults(GoldenFixtures.scanningResults(), scanning: true)
        } else if !arguments.contains("--demo-empty") {
            model.loadSyntheticResults(GoldenFixtures.sampleResults(), scanning: false)
        }
        return model
    }

    func detectLocalSubnet() {
        guard let detected = subnetDetector() else {
            errorMessage = "No active IPv4 network interface found. Enter a CIDR block manually."
            return
        }
        cidrInput = detected.cidr
        errorMessage = nil
        if detected.wasClamped {
            infoMessage = "Detected \(detected.interfaceName) and narrowed the subnet to \(detected.cidr)."
        } else {
            infoMessage = "Detected \(detected.cidr) on \(detected.interfaceName)."
        }
    }

    func applyPreset(_ preset: ScanPreset) {
        cidrInput = preset.cidr
        errorMessage = nil
        infoMessage = "Loaded preset “\(preset.name)” (\(preset.cidr))."
    }

    @discardableResult
    func addPreset(name: String, cidr: String, notes: String = "") throws -> ScanPreset {
        let preset = try ScanPreset.validated(name: name, cidr: cidr, notes: notes, existing: presets)
        presets.append(preset)
        persistPresets()
        return preset
    }

    func updatePreset(id: UUID, name: String, cidr: String, notes: String = "") throws {
        guard let index = presets.firstIndex(where: { $0.id == id }) else { return }
        let updated = try ScanPreset.validated(
            id: id,
            name: name,
            cidr: cidr,
            notes: notes,
            existing: presets,
            excludingID: id
        )
        presets[index] = updated
        persistPresets()
    }

    func deletePreset(id: UUID) {
        presets.removeAll { $0.id == id }
        persistPresets()
    }

    func csvExportString() -> String {
        ResultExporter.csv(from: displayedResults)
    }

    func jsonExportData() throws -> Data {
        try ResultExporter.json(from: displayedResults, cidr: cidrInput)
    }

    private func persistPresets() {
        guard persistChanges else { return }
        preferencesStore.savePresets(presets)
    }
}
