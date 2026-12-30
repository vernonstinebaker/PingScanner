import Foundation

enum SettingsSection: String, CaseIterable, Identifiable {
    case general
    case subnets
    case about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: "General"
        case .subnets: "Saved Subnets"
        case .about: "About"
        }
    }

    var subtitle: String {
        switch self {
        case .general: "Default concurrency, timeout, and display behavior."
        case .subnets: "Manage reusable IPv4 CIDR presets."
        case .about: "Build version, platform notes, and license details."
        }
    }

    var systemImage: String {
        switch self {
        case .general: "slider.horizontal.3"
        case .subnets: "network"
        case .about: "info.circle"
        }
    }
}
