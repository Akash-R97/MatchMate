import Foundation

@MainActor
protocol MatchRepositoryProtocol: AnyObject {
    var hasMoreProfilePages: Bool { get }

    func cachedProfiles() throws -> [MatchProfile]
    func resetPagination()
    func loadNextProfilePage() async throws -> [MatchProfile]
    func updateDecision(_ decision: MatchDecision, for profileID: Int) throws -> [MatchProfile]
    func syncPendingDecisions() async throws -> [MatchProfile]
}
