import Combine
import Foundation

enum MatchListDisplayState: Equatable {
    case loading
    case empty(message: String?)
    case filteredEmpty(message: String)
    case content
}

@MainActor
final class MatchListViewModel: ObservableObject {
    @Published private(set) var profiles: [MatchProfile] = []
    @Published private(set) var isLoading = false
    @Published private(set) var isLoadingMore = false
    @Published private(set) var hasMorePages = false
    @Published private(set) var errorMessage: String?
    @Published var selectedFilter: MatchFilter = .all
    @Published var searchText = ""

    private let repository: any MatchRepositoryProtocol
    private let networkMonitor: any NetworkMonitoring
    private let persistenceController: PersistenceController
    private var cancellables = Set<AnyCancellable>()

    var isOffline: Bool {
        !networkMonitor.isConnected
    }

    var visibleProfiles: [MatchProfile] {
        MatchProfileFilter.filtered(
            profiles: profiles,
            filter: selectedFilter,
            searchText: searchText
        )
    }

    var displayState: MatchListDisplayState {
        if isLoading, profiles.isEmpty {
            return .loading
        }

        if profiles.isEmpty {
            return .empty(message: errorMessage)
        }

        if visibleProfiles.isEmpty {
            return .filteredEmpty(
                message: MatchProfileFilter.filteredEmptyMessage(
                    filter: selectedFilter,
                    searchText: searchText
                )
            )
        }

        return .content
    }

    init(
        repository: any MatchRepositoryProtocol,
        networkMonitor: any NetworkMonitoring,
        persistenceController: PersistenceController
    ) {
        self.repository = repository
        self.networkMonitor = networkMonitor
        self.persistenceController = persistenceController

        networkMonitor.connectionUpdates
            .removeDuplicates()
            .sink { [weak self] isConnected in
                guard isConnected else { return }
                Task { await self?.syncPendingDecisions() }
            }
            .store(in: &cancellables)
    }

    func load() async {
        isLoading = true
        errorMessage = nil

        guard persistenceController.isStoreAvailable else {
            errorMessage = PersistenceError.storeUnavailable.errorDescription
            isLoading = false
            return
        }

        do {
            profiles = try repository.cachedProfiles()
            syncPaginationState()

            if networkMonitor.isConnected {
                repository.resetPagination()
                profiles = try await repository.loadNextProfilePage()
                syncPaginationState()
                profiles = try await repository.syncPendingDecisions()
                syncPaginationState()
            } else if profiles.isEmpty {
                errorMessage = "You're offline and no cached matches are available yet."
                hasMorePages = false
            } else {
                hasMorePages = false
            }
        } catch {
            if profiles.isEmpty {
                errorMessage = error.localizedDescription
            } else {
                errorMessage = "Showing cached matches. \(error.localizedDescription)"
            }
        }

        isLoading = false
    }

    func refresh() async {
        guard persistenceController.isStoreAvailable else {
            errorMessage = PersistenceError.storeUnavailable.errorDescription
            return
        }

        isLoading = profiles.isEmpty
        errorMessage = nil

        do {
            profiles = try repository.cachedProfiles()

            if networkMonitor.isConnected {
                repository.resetPagination()
                profiles = try await repository.loadNextProfilePage()
                syncPaginationState()
                profiles = try await repository.syncPendingDecisions()
                syncPaginationState()
            } else {
                hasMorePages = false
            }
        } catch {
            errorMessage = profiles.isEmpty
                ? error.localizedDescription
                : "Showing cached matches. \(error.localizedDescription)"
        }

        isLoading = false
    }

    func loadMoreIfNeeded(currentProfile: MatchProfile) async {
        guard networkMonitor.isConnected,
              hasMorePages,
              !isLoading,
              !isLoadingMore,
              isNearEnd(currentProfile) else {
            return
        }

        isLoadingMore = true

        do {
            profiles = try await repository.loadNextProfilePage()
            syncPaginationState()
        } catch {
            errorMessage = "Couldn't load more matches. \(error.localizedDescription)"
        }

        isLoadingMore = false
    }

    func decide(_ decision: MatchDecision, for profile: MatchProfile) {
        do {
            profiles = try repository.updateDecision(decision, for: profile.id)
            if networkMonitor.isConnected {
                Task { await syncPendingDecisions() }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func syncPendingDecisions() async {
        if let syncedProfiles = try? await repository.syncPendingDecisions() {
            profiles = syncedProfiles
        }
    }

    private func syncPaginationState() {
        hasMorePages = repository.hasMoreProfilePages
    }

    private func isNearEnd(_ profile: MatchProfile) -> Bool {
        guard let index = visibleProfiles.firstIndex(where: { $0.id == profile.id }) else {
            return false
        }

        return index >= visibleProfiles.count - 2
    }
}

enum MatchFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case undecided = "Pending"
    case accepted = "Accepted"
    case declined = "Declined"

    var id: String { rawValue }
}
