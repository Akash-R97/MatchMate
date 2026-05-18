import Combine
import XCTest
@testable import MatchMate

@MainActor
final class MatchListViewModelTests: XCTestCase {
    func testLoadShowsCachedProfilesWhenOffline() async throws {
        let persistence = PersistenceController(inMemory: true)
        let context = persistence.container.viewContext
        let entity = CachedUserEntity(context: context)
        entity.id = 7
        entity.name = "Offline User"
        entity.email = "offline@example.com"
        entity.city = "Delhi"
        entity.companyName = "MatchMate"
        entity.isDirty = false
        try persistence.saveContext(context)

        let repository = MatchRepository(
            apiClient: FailingUserFetcher(),
            persistenceController: persistence,
            decisionSyncService: DecisionSyncService()
        )

        let viewModel = MatchListViewModel(
            repository: repository,
            networkMonitor: MockNetworkMonitor(isConnected: false),
            persistenceController: persistence
        )

        await viewModel.load()

        XCTAssertEqual(viewModel.profiles.count, 1)
        XCTAssertEqual(viewModel.profiles.first?.name, "Offline User")
        XCTAssertEqual(viewModel.displayState, .content)
        XCTAssertTrue(viewModel.isOffline)
        XCTAssertFalse(viewModel.hasMorePages)
    }

    func testDisplayStateUsesFilteredEmptyWhenSearchHasNoResults() async throws {
        let persistence = PersistenceController(inMemory: true)
        let context = persistence.container.viewContext
        let entity = CachedUserEntity(context: context)
        entity.id = 1
        entity.name = "Leanne Graham"
        entity.email = "leanne@example.com"
        entity.isDirty = false
        try persistence.saveContext(context)

        let repository = MatchRepository(
            apiClient: FailingUserFetcher(),
            persistenceController: persistence,
            decisionSyncService: DecisionSyncService()
        )

        let viewModel = MatchListViewModel(
            repository: repository,
            networkMonitor: MockNetworkMonitor(isConnected: false),
            persistenceController: persistence
        )

        await viewModel.load()
        viewModel.searchText = "zzz"

        if case .filteredEmpty(let message) = viewModel.displayState {
            XCTAssertTrue(message.contains("zzz"))
        } else {
            XCTFail("Expected filtered empty state, got \(viewModel.displayState)")
        }
    }

    func testLoadSurfacesPersistenceUnavailableError() async {
        let persistence = PersistenceController(inMemory: true)
        persistence.setStoreLoadErrorForTesting(NSError(domain: "test", code: 1))

        let viewModel = MatchListViewModel(
            repository: MockMatchRepository(),
            networkMonitor: MockNetworkMonitor(isConnected: true),
            persistenceController: persistence
        )

        await viewModel.load()

        XCTAssertEqual(viewModel.displayState, .empty(message: PersistenceError.storeUnavailable.errorDescription))
    }

    func testLoadMoreAppendsProfilesUntilNoMorePages() async throws {
        let persistence = PersistenceController(inMemory: true)
        let repository = MatchRepository(
            apiClient: PaginatedUserFetcher(),
            persistenceController: persistence,
            decisionSyncService: DecisionSyncService(),
            pageSize: 2
        )

        let viewModel = MatchListViewModel(
            repository: repository,
            networkMonitor: MockNetworkMonitor(isConnected: true),
            persistenceController: persistence
        )

        await viewModel.load()
        XCTAssertEqual(viewModel.profiles.count, 2)
        XCTAssertTrue(viewModel.hasMorePages)

        await viewModel.loadMoreIfNeeded(currentProfile: viewModel.profiles[1])
        XCTAssertEqual(viewModel.profiles.count, 4)
        XCTAssertTrue(viewModel.hasMorePages)

        await viewModel.loadMoreIfNeeded(currentProfile: viewModel.profiles[3])
        XCTAssertEqual(viewModel.profiles.count, 5)
        XCTAssertFalse(viewModel.hasMorePages)
    }
}

@MainActor
private final class MockNetworkMonitor: NetworkMonitoring {
    @Published private(set) var isConnected: Bool

    var connectionUpdates: AnyPublisher<Bool, Never> {
        $isConnected.eraseToAnyPublisher()
    }

    init(isConnected: Bool) {
        self.isConnected = isConnected
    }
}

private struct FailingUserFetcher: UserFetching {
    func fetchUsers(page: Int, limit: Int) async throws -> UserPage {
        throw APIError.requestFailed(500)
    }
}

private struct PaginatedUserFetcher: UserFetching {
    private let users: [APIUser] = [
        makeUser(id: 1, name: "User One"),
        makeUser(id: 2, name: "User Two"),
        makeUser(id: 3, name: "User Three"),
        makeUser(id: 4, name: "User Four"),
        makeUser(id: 5, name: "User Five")
    ]

    func fetchUsers(page: Int, limit: Int) async throws -> UserPage {
        let startIndex = (page - 1) * limit
        guard startIndex < users.count else {
            return UserPage(users: [], hasMore: false)
        }

        let endIndex = min(startIndex + limit, users.count)
        let slice = Array(users[startIndex..<endIndex])
        return UserPage(users: slice, hasMore: endIndex < users.count)
    }

    private static func makeUser(id: Int, name: String) -> APIUser {
        APIUser(
            id: id,
            name: name,
            username: "user\(id)",
            email: "user\(id)@example.com",
            address: APIUser.Address(
                street: "Street",
                suite: "Suite",
                city: "City",
                zipcode: "00000",
                geo: APIUser.Geo(lat: "0", lng: "0")
            ),
            phone: "000",
            website: "example.com",
            company: APIUser.Company(name: "Company", catchPhrase: "Phrase", bs: "bs")
        )
    }
}

@MainActor
private final class MockMatchRepository: MatchRepositoryProtocol {
    var hasMoreProfilePages = false

    func cachedProfiles() throws -> [MatchProfile] { [] }
    func resetPagination() {}
    func loadNextProfilePage() async throws -> [MatchProfile] { [] }
    func updateDecision(_ decision: MatchDecision, for profileID: Int) throws -> [MatchProfile] { [] }
    func syncPendingDecisions() async throws -> [MatchProfile] { [] }
}
