import Combine
import Foundation

protocol UserFetching: Sendable {
    func fetchUsers(page: Int, limit: Int) async throws -> UserPage
}

protocol DecisionSyncing: Sendable {
    func sync(profile: MatchProfile) async throws
}

@MainActor
protocol NetworkMonitoring: AnyObject {
    var isConnected: Bool { get }
    var connectionUpdates: AnyPublisher<Bool, Never> { get }
}
