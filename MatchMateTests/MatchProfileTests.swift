import XCTest
@testable import MatchMate

final class MatchProfileTests: XCTestCase {
    func testInitialsUseFirstTwoNameParts() {
        let profile = MatchProfile.preview(decision: nil)

        XCTAssertEqual(profile.initials, "LG")
    }

    func testDecisionTitleMatchesAssignmentCopy() {
        XCTAssertEqual(MatchDecision.accepted.title, "Match Accepted")
        XCTAssertEqual(MatchDecision.declined.title, "Match Declined")
    }
}

