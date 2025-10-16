import Foundation

/// A minimal user model for demos and tests.
///
/// Conformance:
/// - `Codable` for JSON decoding/encoding
/// - `Equatable` to simplify assertions in tests
public struct User: Codable, Equatable {
    /// Unique identifier of the user.
    public let id: Int
    /// Display name of the user.
    public let name: String
    /// Contact e-mail of the user.
    public let email: String

    /// Creates a new `User`.
    public init(id: Int, name: String, email: String) {
        self.id = id; self.name = name; self.email = email
    }
}

/// Response envelope used by the search demo.
/// Keeps the example focused by mapping to a plain list of strings.
public struct SearchResponse: Codable, Equatable {
    /// The search results (e.g., titles, suggestions).
    public let results: [String]

    /// Creates a new `SearchResponse`.
    public init(results: [String]) { self.results = results }
}
