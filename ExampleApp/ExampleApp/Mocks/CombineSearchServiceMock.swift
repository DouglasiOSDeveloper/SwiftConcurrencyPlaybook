//
//  CombineSearchServiceMock.swift
//  ExampleApp
//
//  Created by Douglas Figueirôa on 16/10/25.
//

import Foundation
import Combine
import CombineDemo
import SharedNetworking

/// Defines the behavior of the search mock for Combine pipelines.
enum MockSearchScenario {
    /// Emits results after a delay.
    case ok(delay: TimeInterval = 0.15)
    /// Emits failures a fixed number of times, then succeeds.
    /// Useful to demo error → retry → success UX.
    case fails(times: Int, delay: TimeInterval = 0.15)
}

/// A mock implementation of `CombineSearchServicing`.
///
/// Produces **deterministic** results from `MockData.searchResults` without networking,
/// allowing you to demonstrate debouncing, empty states, errors and recovery.
///
/// - Note: The publisher completes with `.Never` failure type. Errors are converted to `[]`
///         to keep the UI sample simple; adapt as needed for your app.
final class CombineSearchServiceMock: CombineSearchServicing {

    private let scenario: MockSearchScenario
    private var failCounter = 0

    /// Creates a new search mock.
    ///
    /// - Parameter scenario: The scenario to simulate. Defaults to `.ok()`.
    init(scenario: MockSearchScenario = .ok()) {
        self.scenario = scenario
    }

    /// Returns a publisher of search results based on the provided query.
    ///
    /// - Parameter query: The text input to search for. Empty queries return `[]`.
    /// - Returns: An `AnyPublisher<[String], Never>` that emits after a small delay.
    /// - Important: For `.fails`, the first `times` subscriptions deliver an error
    ///              (mapped to `[]`), and the next one succeeds.
    func searchPublisher(query: String) -> AnyPublisher<[String], Never> {
        let results = MockData.searchResults(for: query, offset: 0, limit: 6)

        switch scenario {
        case .ok(let delay):
            return Just(results)
                .delay(for: .seconds(delay), scheduler: RunLoop.main)
                .eraseToAnyPublisher()

        case .fails(let times, let delay):
            // Simulate N failures, then succeed.
            if failCounter < times {
                failCounter += 1
                return Fail(error: URLError(.cannotConnectToHost))
                    .delay(for: .seconds(delay), scheduler: RunLoop.main)
                    .replaceError(with: []) // keep Failure == Never for simplicity
                    .eraseToAnyPublisher()
            } else {
                return Just(results)
                    .delay(for: .seconds(delay), scheduler: RunLoop.main)
                    .eraseToAnyPublisher()
            }
        }
    }
}
