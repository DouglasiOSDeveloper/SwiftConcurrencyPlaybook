import Foundation

/// A minimal abstraction over `URLSession` used to enable dependency injection in tests.
public protocol URLSessioning {
    /// Performs a data task and returns the payload and response.
    func data(from url: URL) async throws -> (Data, URLResponse)
}
extension URLSession: URLSessioning {}

/// A tiny HTTP client that decodes JSON into strongly-typed models.
///
/// Goals:
/// - Keep networking **thin** and **composable**.
/// - Allow **testability** via `URLSessioning`.
/// - Centralize API endpoints under `HTTPClient.API`.
public final class HTTPClient {

    // MARK: - Dependencies

    private let session: URLSessioning

    /// Creates an HTTP client.
    ///
    /// - Parameter session: The session abstraction (inject a stub in tests).
    public init(session: URLSessioning = URLSession.shared) { self.session = session }

    // MARK: - Endpoints

    public enum API {
        /// Returns the URL for a user detail endpoint.
        ///
        /// - Parameter id: The user identifier (defaults to `1`).
        /// - Note: Replace with your own endpoint or a local mock server for full independence.
        public static func userURL(id: Int = 1) -> URL {
            URL(string: "https://mocki.io/v1/0d3a7c9a-9e9d-4a4a-9e3a-aaa000111222")!
        }

        /// Returns the URL for a search endpoint.
        ///
        /// - Parameter query: The plain query string (will be appended as `?q=`).
        /// - Note: Replace with your own endpoint or a local mock server for full independence.
        public static func searchURL(query: String) -> URL {
            URL(string: "https://mocki.io/v1/93f6e8f3-aaaa-bbbb-cccc-ddddeeefff00?q=\(query)")!
        }
    }

    // MARK: - Requests

    /// Fetches and decodes a JSON resource from a URL.
    ///
    /// - Parameter url: The resource URL.
    /// - Returns: A decoded value of type `T`.
    /// - Throws: Transport or decoding errors.
    /// - Important: Uses `JSONDecoder()` with default configuration; customize as needed.
    public func get<T: Decodable>(_ url: URL) async throws -> T {
        let (data, _) = try await session.data(from: url)
        return try JSONDecoder().decode(T.self, from: data)
    }
}
