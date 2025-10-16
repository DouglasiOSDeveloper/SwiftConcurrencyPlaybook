import Foundation
import Combine
import SharedNetworking

/// Describes a Combine-based search source producing result streams over time.
public protocol CombineSearchServicing {
    /// Returns a publisher that emits search results for the given query.
    ///
    /// - Parameter query: The input text to search for. Empty queries should emit `[]`.
    /// - Returns: A publisher of `[String]` with `Never` failure for UI simplicity.
    /// - Note: Real apps may choose a typed `Result` model and expose typed errors.
    func searchPublisher(query: String) -> AnyPublisher<[String], Never>
}

/// Default implementation backed by `URLSession.DataTaskPublisher`.
///
/// Pipeline:
/// 1. Perform network request
/// 2. Decode `SearchResponse`
/// 3. Map to `[String]`
/// 4. Replace errors with `[]` to keep `Failure == Never` (UI-friendly)
public final class CombineSearchService: CombineSearchServicing {

    /// Creates a new instance.
    public init() {}

    /// Produces a debounced-friendly search publisher for a query.
    ///
    /// - Parameter query: The input text to search for.
    /// - Returns: An `AnyPublisher<[String], Never>` stream of results.
    /// - Note: Upstream errors are converted to `[]`. Adjust to your error model as needed.
    public func searchPublisher(query: String) -> AnyPublisher<[String], Never> {
        guard !query.isEmpty else { return Just([]).eraseToAnyPublisher() }
        let url = SharedNetworking.HTTPClient.API.searchURL(query: query)

        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: SearchResponse.self, decoder: JSONDecoder())
            .map(\.results)
            .replaceError(with: [])
            .eraseToAnyPublisher()
    }
}
