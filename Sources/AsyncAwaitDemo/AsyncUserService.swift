import Foundation
import SharedNetworking

/// Describes an async source of `User` data.
/// Conformers may fetch from network, disk, or return mock data.
public protocol AsyncUserServicing {
    /// Fetches a user by identifier.
    ///
    /// - Parameter id: The user identifier to load.
    /// - Returns: A `User` instance for the given `id`.
    /// - Throws: Any error produced by the underlying data source (e.g. network).
    /// - Note: Designed to be awaited from the **MainActor** callers through a ViewModel.
    func fetchUser(id: Int) async throws -> User
}

/// Default implementation backed by `SharedNetworking.HTTPClient`.
///
/// This service intentionally remains thin:
/// it converts a typed endpoint into a decoded `User`, leaving retry/caching
/// decisions to higher layers (composition, decorators, or the networking client).
public final class AsyncUserService: AsyncUserServicing {

    /// The HTTP client used to perform requests.
    private let client: SharedNetworking.HTTPClient

    /// Creates a service with an optional client (default is shared URLSession).
    ///
    /// - Parameter client: The HTTP client abstraction (injectable for testing).
    public init(client: SharedNetworking.HTTPClient = .init()) {
        self.client = client
    }

    /// Fetches a user by id using the shared networking layer.
    ///
    /// - Parameter id: The user identifier to load.
    /// - Returns: A decoded `User`.
    /// - Throws: Decoding errors or transport errors from `HTTPClient`.
    public func fetchUser(id: Int) async throws -> User {
        try await client.get(SharedNetworking.HTTPClient.API.userURL(id: id))
    }
}
