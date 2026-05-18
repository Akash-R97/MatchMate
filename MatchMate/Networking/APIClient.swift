import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case requestFailed(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL could not be created."
        case .invalidResponse:
            return "The server returned an invalid response."
        case .requestFailed(let statusCode):
            return "The request failed with status code \(statusCode)."
        }
    }
}

struct APIClient: UserFetching {
    static let defaultPageSize = 5

    private let session: URLSession
    private let decoder: JSONDecoder
    private let baseURLString = "https://jsonplaceholder.typicode.com"

    init(session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.session = session
        self.decoder = decoder
    }

    func fetchUsers(page: Int, limit: Int) async throws -> UserPage {
        guard var components = URLComponents(string: "\(baseURLString)/users") else {
            throw APIError.invalidURL
        }

        components.queryItems = [
            URLQueryItem(name: "_page", value: String(page)),
            URLQueryItem(name: "_limit", value: String(limit))
        ]

        guard let url = components.url else {
            throw APIError.invalidURL
        }

        let (data, response) = try await session.loggedData(from: url)
        try HTTPResponseValidator.validate(response)
        let users = try decoder.decode([APIUser].self, from: data)
        let hasMore = HTTPPagination.hasNextPage(in: response) && !users.isEmpty

        return UserPage(users: users, hasMore: hasMore)
    }
}
