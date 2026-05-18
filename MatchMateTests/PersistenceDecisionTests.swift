import XCTest
@testable import MatchMate

@MainActor
final class PersistenceDecisionTests: XCTestCase {
    func testDecisionPersistsAndMarksProfileDirty() throws {
        let persistence = PersistenceController(inMemory: true)
        let context = persistence.container.viewContext
        let entity = CachedUserEntity(context: context)
        entity.id = 42
        entity.name = "Mira Shah"
        entity.username = "mira"
        entity.email = "mira@example.com"
        entity.city = "Mumbai"
        entity.companyName = "Match Labs"
        entity.catchPhrase = "Thoughtful matches, carefully made"
        entity.isDirty = false
        try persistence.saveContext(context)

        let repository = MatchRepository(
            apiClient: APIClient(),
            persistenceController: persistence,
            decisionSyncService: DecisionSyncService()
        )

        let profiles = try repository.updateDecision(.accepted, for: 42)
        let savedProfile = try XCTUnwrap(profiles.first)

        XCTAssertEqual(savedProfile.id, 42)
        XCTAssertEqual(savedProfile.decision, .accepted)
        XCTAssertTrue(savedProfile.isPendingSync)
        XCTAssertEqual(savedProfile.locationSummary, "Mumbai")
    }
}
