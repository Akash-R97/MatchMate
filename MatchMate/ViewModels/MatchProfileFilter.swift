import Foundation

enum MatchProfileFilter {
    static func filtered(
        profiles: [MatchProfile],
        filter: MatchFilter,
        searchText: String
    ) -> [MatchProfile] {
        profiles
            .filter { matchesFilter($0, filter: filter) }
            .filter { matchesSearch($0, searchText: searchText) }
    }

    static func filteredEmptyMessage(filter: MatchFilter, searchText: String) -> String {
        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedSearch.isEmpty {
            return "No matches match \"\(trimmedSearch)\"."
        }

        switch filter {
        case .all:
            return "No matches are available."
        case .undecided:
            return "No pending matches to review."
        case .accepted:
            return "No accepted matches yet."
        case .declined:
            return "No declined matches yet."
        }
    }

    private static func matchesFilter(_ profile: MatchProfile, filter: MatchFilter) -> Bool {
        switch filter {
        case .all:
            return true
        case .undecided:
            return profile.decision == nil
        case .accepted:
            return profile.decision == .accepted
        case .declined:
            return profile.decision == .declined
        }
    }

    private static func matchesSearch(_ profile: MatchProfile, searchText: String) -> Bool {
        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSearch.isEmpty else { return true }

        let query = trimmedSearch.lowercased()
        return [
            profile.name,
            profile.city,
            profile.companyName,
            profile.email
        ].contains { $0.lowercased().contains(query) }
    }
}
