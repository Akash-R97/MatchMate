import CoreData
import Foundation

enum PersistenceError: LocalizedError {
    case storeUnavailable

    var errorDescription: String? {
        switch self {
        case .storeUnavailable:
            return "Local storage is unavailable. Restart the app and try again."
        }
    }
}

final class PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer
    private(set) var storeLoadError: Error?

    #if DEBUG
    func setStoreLoadErrorForTesting(_ error: Error?) {
        storeLoadError = error
    }
    #endif

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "MatchMate", managedObjectModel: Self.makeModel())

        if let description = container.persistentStoreDescriptions.first {
            if inMemory {
                description.url = URL(fileURLWithPath: "/dev/null")
            }
            description.shouldMigrateStoreAutomatically = true
            description.shouldInferMappingModelAutomatically = true
        }

        container.loadPersistentStores { [weak self] _, error in
            if let error {
                self?.storeLoadError = error
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    var isStoreAvailable: Bool {
        storeLoadError == nil
    }

    func saveContext(_ context: NSManagedObjectContext) throws {
        if context.hasChanges {
            try context.save()
        }
    }

    func performBackgroundTask<T>(_ work: @escaping (NSManagedObjectContext) throws -> T) async throws -> T {
        try await withCheckedThrowingContinuation { continuation in
            container.performBackgroundTask { context in
                context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
                do {
                    let value = try work(context)
                    try self.saveContext(context)
                    continuation.resume(returning: value)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        let entity = NSEntityDescription()
        entity.name = "CachedUserEntity"
        entity.managedObjectClassName = NSStringFromClass(CachedUserEntity.self)

        entity.properties = [
            attribute("id", .integer64AttributeType, isOptional: false),
            attribute("name", .stringAttributeType),
            attribute("username", .stringAttributeType),
            attribute("email", .stringAttributeType),
            attribute("phone", .stringAttributeType),
            attribute("website", .stringAttributeType),
            attribute("street", .stringAttributeType),
            attribute("suite", .stringAttributeType),
            attribute("city", .stringAttributeType),
            attribute("zipcode", .stringAttributeType),
            attribute("latitude", .stringAttributeType),
            attribute("longitude", .stringAttributeType),
            attribute("companyName", .stringAttributeType),
            attribute("catchPhrase", .stringAttributeType),
            attribute("avatarURL", .stringAttributeType),
            attribute("decisionRawValue", .stringAttributeType),
            attribute("updatedAt", .dateAttributeType),
            attribute("isDirty", .booleanAttributeType, isOptional: false, defaultValue: false)
        ]

        let idConstraint = [["id"]]
        entity.uniquenessConstraints = idConstraint
        model.entities = [entity]
        return model
    }

    private static func attribute(
        _ name: String,
        _ type: NSAttributeType,
        isOptional: Bool = true,
        defaultValue: Any? = nil
    ) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = type
        attribute.isOptional = isOptional
        attribute.defaultValue = defaultValue
        return attribute
    }
}
