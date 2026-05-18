import Foundation
@testable import MatchMate

extension MatchProfile {
    static func preview(decision: MatchDecision?) -> MatchProfile {
        MatchProfile(
            id: 1,
            name: "Leanne Graham",
            username: "Bret",
            email: "leanne@example.com",
            phone: "1-770-736-8031",
            website: "hildegard.org",
            city: "Gwenborough",
            addressLine: "Kulas Light, Apt. 556",
            latitude: "-37.3159",
            longitude: "81.1496",
            companyName: "Romaguera-Crona",
            catchPhrase: "Multi-layered client-server neural-net",
            avatarURL: URL(string: "https://i.pravatar.cc/320?u=leanne@example.com"),
            decision: decision,
            isPendingSync: decision != nil,
            updatedAt: Date()
        )
    }
}
