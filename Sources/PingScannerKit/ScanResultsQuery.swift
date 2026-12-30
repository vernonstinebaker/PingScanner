import Foundation

public enum ScanResultsQuery {
    public static func apply(
        results: [HostScanResult],
        showNoResponseHosts: Bool,
        statusFilter: ScanStatusFilter,
        searchQuery: String,
        sortOrder: ScanSortOrder
    ) -> [HostScanResult] {
        let trimmedQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let filtered = results.filter { result in
            if !showNoResponseHosts, result.status.isUnreachable, statusFilter != .unreachable {
                return false
            }

            switch statusFilter {
            case .all:
                break
            case .active:
                guard result.status.isReachable else { return false }
            case .unreachable:
                guard result.status.isUnreachable else { return false }
            case .issues:
                guard result.status.isIssue else { return false }
            }

            if !trimmedQuery.isEmpty {
                let matchesAddress = result.address.lowercased().contains(trimmedQuery)
                let matchesStatus = result.status.displayText.lowercased().contains(trimmedQuery)
                    || result.status.shortLabel.lowercased().contains(trimmedQuery)
                guard matchesAddress || matchesStatus else { return false }
            }

            return true
        }

        return sort(filtered, by: sortOrder)
    }

    private static func sort(_ results: [HostScanResult], by sortOrder: ScanSortOrder) -> [HostScanResult] {
        results.sorted { lhs, rhs in
            switch sortOrder {
            case .ipAddress:
                compareAddresses(lhs.address, rhs.address)
            case .status:
                if lhs.status.sortRank != rhs.status.sortRank {
                    lhs.status.sortRank < rhs.status.sortRank
                } else {
                    compareAddresses(lhs.address, rhs.address)
                }
            case .latency:
                compareLatencies(lhs, rhs)
            }
        }
    }

    private static func compareLatencies(_ lhs: HostScanResult, _ rhs: HostScanResult) -> Bool {
        switch (lhs.latency, rhs.latency) {
        case let (left?, right?):
            if left != right {
                return left < right
            }
            return compareAddresses(lhs.address, rhs.address)
        case (_?, nil):
            return true
        case (nil, _?):
            return false
        case (nil, nil):
            if lhs.status.sortRank != rhs.status.sortRank {
                return lhs.status.sortRank < rhs.status.sortRank
            }
            return compareAddresses(lhs.address, rhs.address)
        }
    }

    private static func compareAddresses(_ lhs: String, _ rhs: String) -> Bool {
        switch (IPv4Address(string: lhs), IPv4Address(string: rhs)) {
        case let (left?, right?):
            left < right
        default:
            lhs < rhs
        }
    }
}
