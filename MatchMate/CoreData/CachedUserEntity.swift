import CoreData
import Foundation

@objc(CachedUserEntity)
final class CachedUserEntity: NSManagedObject {
    @NSManaged var id: Int64
    @NSManaged var name: String?
    @NSManaged var username: String?
    @NSManaged var email: String?
    @NSManaged var phone: String?
    @NSManaged var website: String?
    @NSManaged var street: String?
    @NSManaged var suite: String?
    @NSManaged var city: String?
    @NSManaged var zipcode: String?
    @NSManaged var latitude: String?
    @NSManaged var longitude: String?
    @NSManaged var companyName: String?
    @NSManaged var catchPhrase: String?
    @NSManaged var avatarURL: String?
    @NSManaged var decisionRawValue: String?
    @NSManaged var updatedAt: Date?
    @NSManaged var isDirty: Bool
}

extension CachedUserEntity {
    @nonobjc class func fetchRequest() -> NSFetchRequest<CachedUserEntity> {
        NSFetchRequest<CachedUserEntity>(entityName: "CachedUserEntity")
    }
}
