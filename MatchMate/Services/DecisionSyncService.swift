import Foundation

struct DecisionSyncService: DecisionSyncing {
    private let session: URLSession
    private let syncURLString = "https://jsonplaceholder.typicode.com/posts"

    init(session: URLSession = .shared) {
        self.session = session
    }

    func sync(profile: MatchProfile) async throws {
        guard let decision = profile.decision else { return }
        guard let syncURL = URL(string: syncURLString) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: syncURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(
            DecisionPayload(
                userId: profile.id,
                decision: decision.rawValue,
                decidedAt: ISO8601DateFormatter().string(from: Date())
            )
        )

        let (_, response) = try await session.loggedData(for: request)
        try HTTPResponseValidator.validate(response)
    }
}

private struct DecisionPayload: Encodable {
    let userId: Int
    let decision: String
    let decidedAt: String
}
