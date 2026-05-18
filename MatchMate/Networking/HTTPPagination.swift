import Foundation

enum HTTPPagination {
    static func hasNextPage(in response: URLResponse) -> Bool {
        guard let httpResponse = response as? HTTPURLResponse,
              let linkHeader = httpResponse.value(forHTTPHeaderField: "Link") else {
            return false
        }

        return linkHeader.contains("rel=\"next\"")
    }
}
