import Foundation

public enum ScanPresetValidationError: Error, Equatable, Sendable, LocalizedError {
    case emptyName
    case invalidCIDR
    case duplicateCIDR(String)

    public var errorDescription: String? {
        switch self {
        case .emptyName:
            "Enter a name for this subnet preset."
        case .invalidCIDR:
            "Enter a valid IPv4 CIDR block (for example, 192.0.2.0/24)."
        case let .duplicateCIDR(cidr):
            "A preset for \(cidr) already exists."
        }
    }
}

public struct ScanPreset: Identifiable, Equatable, Hashable, Sendable, Codable {
    public let id: UUID
    public var name: String
    public var cidr: String
    public var notes: String

    public init(id: UUID = UUID(), name: String, cidr: String, notes: String = "") {
        self.id = id
        self.name = name
        self.cidr = cidr
        self.notes = notes
    }

    public static func validated(
        id: UUID = UUID(),
        name: String,
        cidr: String,
        notes: String = "",
        existing: [ScanPreset],
        excludingID: UUID? = nil
    ) throws -> ScanPreset {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            throw ScanPresetValidationError.emptyName
        }
        guard let block = CIDRBlock(cidr: cidr) else {
            throw ScanPresetValidationError.invalidCIDR
        }
        let canonical = block.canonicalCIDR
        let isDuplicate = existing.contains { preset in
            preset.id != excludingID && preset.cidr == canonical
        }
        if isDuplicate {
            throw ScanPresetValidationError.duplicateCIDR(canonical)
        }
        return ScanPreset(
            id: id,
            name: trimmedName,
            cidr: canonical,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}
