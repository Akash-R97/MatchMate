import XCTest
@testable import MatchMate

final class MatchProfileFilterTests: XCTestCase {
    func testSearchFiltersByName() {
        let profiles = [
            MatchProfile.preview(decision: nil),
            MatchProfile(
                id: 2,
                name: "Jane Cooper",
                username: "jane",
                email: "jane@example.com",
                phone: "",
                website: "",
                city: "Boston",
                addressLine: "",
                latitude: "",
                longitude: "",
                companyName: "Acme",
                catchPhrase: "",
                avatarURL: nil,
                decision: nil,
                isPendingSync: false,
                updatedAt: nil
            )
        ]

        let filtered = MatchProfileFilter.filtered(
            profiles: profiles,
            filter: .all,
            searchText: "jane"
        )

        XCTAssertEqual(filtered.map(\.id), [2])
    }

    func testFilterAcceptedProfilesOnly() {
        let accepted = MatchProfile.preview(decision: .accepted)
        let undecided = MatchProfile.preview(decision: nil)

        let filtered = MatchProfileFilter.filtered(
            profiles: [accepted, undecided],
            filter: .accepted,
            searchText: ""
        )

        XCTAssertEqual(filtered.count, 1)
        XCTAssertEqual(filtered.first?.decision, .accepted)
    }

    func testFilteredEmptyMessageForSearch() {
        let message = MatchProfileFilter.filteredEmptyMessage(filter: .all, searchText: "Mira")

        XCTAssertTrue(message.contains("Mira"))
    }
}
