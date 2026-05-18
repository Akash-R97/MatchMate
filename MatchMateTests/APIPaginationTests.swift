import XCTest
@testable import MatchMate

final class APIPaginationTests: XCTestCase {
    func testHasNextPageWhenLinkHeaderIncludesNextRelation() {
        let response = HTTPURLResponse(
            url: URL(string: "https://jsonplaceholder.typicode.com/users")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: [
                "Link": #"<https://jsonplaceholder.typicode.com/users?_page=2&_limit=3>; rel="next""#
            ]
        )!

        XCTAssertTrue(HTTPPagination.hasNextPage(in: response))
    }

    func testHasNoNextPageOnFinalPageLinkHeader() {
        let response = HTTPURLResponse(
            url: URL(string: "https://jsonplaceholder.typicode.com/users")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: [
                "Link": #"<https://jsonplaceholder.typicode.com/users?_page=3&_limit=3>; rel="prev""#
            ]
        )!

        XCTAssertFalse(HTTPPagination.hasNextPage(in: response))
    }
}
