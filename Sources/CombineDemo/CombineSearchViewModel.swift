import Foundation
import Combine

/// A minimal ViewModel that demonstrates a **debounced** Combine search pipeline.
///
/// Responsibilities:
/// - Exposes `query` (user input) and derived `results`.
/// - Debounces text changes to reduce network churn.
/// - Composes with a service to obtain results as a stream.
/// - Delivers updates on the **main run loop** for SwiftUI.
///
/// Notes:
/// - The service is injectable, enabling reliable tests (stubs, fakes).
/// - The pipeline keeps `Failure == Never` to simplify demo UI; adapt as needed.
public final class CombineSearchViewModel: ObservableObject {

    // MARK: - Input / Output

    /// Two-way bound to a text field.
    @Published public var query: String = ""

    /// The latest search results produced by the pipeline.
    @Published public private(set) var results: [String] = []

    // MARK: - Dependencies

    private let service: CombineSearchServicing
    private var bag = Set<AnyCancellable>()

    // MARK: - Init

    /// Creates a ViewModel and immediately binds the search pipeline.
    ///
    /// - Parameter service: The search service (defaults to `CombineSearchService`).
    public init(service: CombineSearchServicing = CombineSearchService()) {
        self.service = service
        bind()
    }

    // MARK: - Pipeline

    /// Wires `query` → debounce → removeDuplicates → flatMap(service) → main thread sink.
    private func bind() {
        $query
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .flatMap { [service] q in service.searchPublisher(query: q) }
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.results = $0 }
            .store(in: &bag)
    }
}
