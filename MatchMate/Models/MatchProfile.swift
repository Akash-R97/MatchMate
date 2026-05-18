import Foundation

struct MatchProfile: Identifiable, Equatable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let phone: String
    let website: String
    let city: String
    let addressLine: String
    let latitude: String
    let longitude: String
    let companyName: String
    let catchPhrase: String
    let avatarURL: URL?
    let decision: MatchDecision?
    let isPendingSync: Bool
    let updatedAt: Date?

    var age: Int {
        24 + abs(id * 7 + name.count) % 16
    }

    var initials: String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap(\.first)
        return String(letters).uppercased()
    }

    var locationSummary: String {
        city.isEmpty ? addressLine : city
    }
}

extension MatchProfile {
    init(entity: CachedUserEntity) {
        let userID = Int(entity.id)
        id = userID
        name = entity.name ?? "Unknown Match"
        username = entity.username ?? ""
        email = entity.email ?? ""
        phone = entity.phone ?? ""
        website = entity.website ?? ""
        city = entity.city ?? ""
        latitude = entity.latitude ?? ""
        longitude = entity.longitude ?? ""
        companyName = entity.companyName ?? ""
        catchPhrase = entity.catchPhrase ?? ""
        decision = entity.decisionRawValue.flatMap(MatchDecision.init(rawValue:))
        isPendingSync = entity.isDirty
        updatedAt = entity.updatedAt

        let rawAddressParts: [String?] = [entity.street, entity.suite, entity.zipcode]
        let addressParts = rawAddressParts.compactMap { value -> String? in
            guard let value, !value.isEmpty else { return nil }
            return value
        }
        addressLine = addressParts.joined(separator: ", ")
        avatarURL = entity.avatarURL.flatMap(URL.init(string:))
    }
}
