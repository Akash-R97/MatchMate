import Foundation

enum NetworkLogger {
    static func log(request: URLRequest) {
        let method = request.httpMethod ?? "GET"
        let url = request.url?.absoluteString ?? "unknown URL"

        print("➡️ API REQUEST")
        print("   \(method) \(url)")

        if let headers = request.allHTTPHeaderFields, !headers.isEmpty {
            print("   Headers: \(headers)")
        }

        if let body = request.httpBody, let bodyString = prettyJSONString(from: body) {
            print("   Body: \(bodyString)")
        }
    }

    static func log(response: URLResponse, data: Data) {
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
        let url = response.url?.absoluteString ?? "unknown URL"

        print("⬅️ API RESPONSE")
        print("   \(statusCode) \(url)")

        if let headers = (response as? HTTPURLResponse)?.allHeaderFields as? [String: Any], !headers.isEmpty {
            print("   Headers: \(headers)")
        }

        if let bodyString = prettyJSONString(from: data), !bodyString.isEmpty {
            print("   Body: \(bodyString)")
        } else if data.isEmpty {
            print("   Body: <empty>")
        }
    }

    static func log(error: Error, for request: URLRequest) {
        let method = request.httpMethod ?? "GET"
        let url = request.url?.absoluteString ?? "unknown URL"

        print("❌ API ERROR")
        print("   \(method) \(url)")
        print("   \(error.localizedDescription)")
    }

    private static func prettyJSONString(from data: Data) -> String? {
        guard !data.isEmpty else { return nil }

        if let object = try? JSONSerialization.jsonObject(with: data),
           let prettyData = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]),
           let prettyString = String(data: prettyData, encoding: .utf8) {
            return prettyString
        }

        return String(data: data, encoding: .utf8)
    }
}

extension URLSession {
    func loggedData(for request: URLRequest) async throws -> (Data, URLResponse) {
        NetworkLogger.log(request: request)

        do {
            let (data, response) = try await data(for: request)
            NetworkLogger.log(response: response, data: data)
            return (data, response)
        } catch {
            NetworkLogger.log(error: error, for: request)
            throw error
        }
    }

    func loggedData(from url: URL) async throws -> (Data, URLResponse) {
        try await loggedData(for: URLRequest(url: url))
    }
}
