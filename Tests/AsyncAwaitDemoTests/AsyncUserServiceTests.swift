import XCTest
@testable import AsyncAwaitDemo
@testable import SharedNetworking

/// Verifies that `AsyncUserService` decodes a `User` correctly using a stubbed session.
final class AsyncUserServiceTests: XCTestCase {

    /// A tiny `URLSessioning` stub that returns a fixed JSON payload.
    final class SessionStub: URLSessioning {
        func data(from url: URL) async throws -> (Data, URLResponse) {
            let json = #"{"id":1,"name":"Jane","email":"jane@example.com"}"#
            let data = Data(json.utf8)
            let resp = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (data, resp)
        }
    }

    /// Ensures `fetchUser(id:)` decodes the `name` as expected.
    func test_fetchUser_decodes() async throws {
        // Arrange
        let client = HTTPClient(session: SessionStub())
        let service = AsyncUserService(client: client)

        // Act
        let user = try await service.fetchUser(id: 1)

        // Assert
        XCTAssertEqual(user.name, "Jane")
    }
}
