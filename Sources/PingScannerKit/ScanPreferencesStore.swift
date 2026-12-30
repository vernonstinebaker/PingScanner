import Foundation

public final class ScanPreferencesStore {
    private enum Keys {
        static let configuration = "pingscanner.configuration.v1"
        static let presets = "pingscanner.presets.v1"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func loadConfiguration() -> ScanConfiguration {
        guard
            let data = userDefaults.data(forKey: Keys.configuration),
            let decoded = try? decoder.decode(ScanConfiguration.self, from: data) else
        {
            return .default
        }
        return decoded
    }

    public func saveConfiguration(_ configuration: ScanConfiguration) {
        guard let data = try? encoder.encode(configuration) else { return }
        userDefaults.set(data, forKey: Keys.configuration)
    }

    public func loadPresets() -> [ScanPreset] {
        guard
            let data = userDefaults.data(forKey: Keys.presets),
            let decoded = try? decoder.decode([ScanPreset].self, from: data) else
        {
            return []
        }
        return decoded
    }

    public func savePresets(_ presets: [ScanPreset]) {
        guard let data = try? encoder.encode(presets) else { return }
        userDefaults.set(data, forKey: Keys.presets)
    }
}
