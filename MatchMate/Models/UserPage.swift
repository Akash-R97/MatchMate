import Foundation

struct UserPage: Sendable, Equatable {
    let users: [APIUser]
    let hasMore: Bool
}
