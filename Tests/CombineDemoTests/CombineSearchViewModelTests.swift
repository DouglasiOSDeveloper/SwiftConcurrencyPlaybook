import XCTest
import Combine
@testable import CombineDemo

/// Verifies that `CombineSearchViewModel` updates `results` after a query change.
final class CombineSearchViewModelTests: XCTestCase {
    private var bag = Set<AnyCancellable>()

    /// A tiny Combine service stub returning deterministic results based on the query.
    struct SvcStub: CombineSearchServicing {
        func searchPublisher(query: String) -> AnyPublisher<[String], Never> {
            Just(query.isEmpty ? [] : ["\(query)-1","\(query)-2"]).eraseToAnyPublisher()
        }
    }

    /// After assigning `query`, the debounced pipeline should eventually publish results.
    func test_query_updates_results() {
        // Arrange
        let vm = CombineSearchViewModel(service: SvcStub())
        let exp = expectation(description: "results updated")

        // Observe `results` changes; ignore the initial empty emission.
        vm.$results
            .dropFirst()
            .sink { results in
                if results == ["ios-1","ios-2"] { exp.fulfill() }
            }
            .store(in: &bag)

        // Act
        vm.query = "ios"

        // Assert
        wait(for: [exp], timeout: 1.0)
    }
}
