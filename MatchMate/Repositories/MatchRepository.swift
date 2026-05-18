import CoreData
import Foundation

@MainActor
final class MatchRepository: MatchRepositoryProtocol {
    private let apiClient: any UserFetching
    private let persistenceController: PersistenceController
    private let decisionSyncService: any DecisionSyncing
    private let pageSize: Int

    private var nextPage = 1
    private(set) var hasMoreProfilePages = true

    private var context: NSManagedObjectContext {
        persistenceController.container.viewContext
    }

    init(
        apiClient: any UserFetching,
        persistenceController: PersistenceController,
        decisionSyncService: any DecisionSyncing,
        pageSize: Int = APIClient.defaultPageSize
    ) {
        self.apiClient = apiClient
        self.persistenceController = persistenceController
        self.decisionSyncService = decisionSyncService
        self.pageSize = pageSize
    }

    func cachedProfiles() throws -> [MatchProfile] {
        try fetchEntities().map(MatchProfile.init(entity:))
    }

    func resetPagination() {
        nextPage = 1
        hasMoreProfilePages = true
    }

    func loadNextProfilePage() async throws -> [MatchProfile] {
        guard hasMoreProfilePages else {
            return try cachedProfiles()
        }

        let page = try await apiClient.fetchUsers(page: nextPage, limit: pageSize)
        try await persistenceController.performBackgroundTask { context in
            try self.merge(users: page.users, in: context)
        }

        nextPage += 1
        hasMoreProfilePages = page.hasMore

        return try cachedProfiles()
    }

    func updateDecision(_ decision: MatchDecision, for profileID: Int) throws -> [MatchProfile] {
        let request = CachedUserEntity.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %d", profileID)

        guard let entity = try context.fetch(request).first else {
            return try cachedProfiles()
        }

        entity.decisionRawValue = decision.rawValue
        entity.isDirty = true
        entity.updatedAt = Date()
        try persistenceController.saveContext(context)
        return try cachedProfiles()
    }

    func syncPendingDecisions() async throws -> [MatchProfile] {
        let dirtyProfiles = try cachedProfiles().filter { $0.isPendingSync && $0.decision != nil }

        for profile in dirtyProfiles {
            try await decisionSyncService.sync(profile: profile)
            try await markSynced(profileID: profile.id)
        }

        return try cachedProfiles()
    }

    private func merge(users: [APIUser], in context: NSManagedObjectContext) throws {
        for user in users {
            let entity = try entity(for: user.id, in: context)
            entity.id = Int64(user.id)
            entity.name = user.name
            entity.username = user.username
            entity.email = user.email
            entity.phone = user.phone
            entity.website = user.website
            entity.street = user.address.street
            entity.suite = user.address.suite
            entity.city = user.address.city
            entity.zipcode = user.address.zipcode
            entity.latitude = user.address.geo.lat
            entity.longitude = user.address.geo.lng
            entity.companyName = user.company.name
            entity.catchPhrase = user.company.catchPhrase
            entity.avatarURL = "https://i.pravatar.cc/320?u=\(user.email)"
            entity.updatedAt = Date()
        }
    }

    private func markSynced(profileID: Int) async throws {
        try await persistenceController.performBackgroundTask { context in
            let request = CachedUserEntity.fetchRequest()
            request.fetchLimit = 1
            request.predicate = NSPredicate(format: "id == %d", profileID)

            guard let entity = try context.fetch(request).first else { return }
            entity.isDirty = false
            entity.updatedAt = Date()
        }
    }

    private func fetchEntities() throws -> [CachedUserEntity] {
        let request = CachedUserEntity.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "id", ascending: true)
        ]
        return try context.fetch(request)
    }

    private func entity(for id: Int, in context: NSManagedObjectContext) throws -> CachedUserEntity {
        let request = CachedUserEntity.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %d", id)

        if let existing = try context.fetch(request).first {
            return existing
        }

        return CachedUserEntity(context: context)
    }
}
