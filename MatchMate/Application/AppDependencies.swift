import Foundation

@MainActor
enum AppDependencies {
    static func makeMatchListViewModel(
        persistenceController: PersistenceController = .shared
    ) -> MatchListViewModel {
        let apiClient = APIClient()
        let decisionSyncService = DecisionSyncService()
        let repository = MatchRepository(
            apiClient: apiClient,
            persistenceController: persistenceController,
            decisionSyncService: decisionSyncService
        )

        return MatchListViewModel(
            repository: repository,
            networkMonitor: NetworkMonitor(),
            persistenceController: persistenceController
        )
    }
}
