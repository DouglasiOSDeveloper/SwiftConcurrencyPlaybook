//
//  AsyncUserServiceMock.swift
//  ExampleApp
//
//  Created by Douglas Figueirôa on 16/10/25.
//

import Foundation
import SharedNetworking
import AsyncAwaitDemo

/// Describes how the mock should behave when fetching a user.
enum MockUserScenario {
    /// Returns a user successfully after an artificial delay.
    case ok(delay: TimeInterval = 0.25)
    /// Simulates a "not found" error after an artificial delay.
    case notFound(delay: TimeInterval = 0.15)
}

/// A mock implementation of `AsyncUserServicing`.
///
/// Use this type to drive the UI and unit tests **without hitting the network**.
/// You can switch scenarios to demonstrate *loading*, *success* and *error* states.
///
/// - Note: For `.ok`, the returned user is looked up by `id` inside `MockData.users`.
///         If no user matches the provided `id`, it falls back to `MockData.currentUser`.
final class AsyncUserServiceMock: AsyncUserServicing {

    /// The currently configured behavior of this mock.
    let scenario: MockUserScenario

    /// Creates a new mock service.
    ///
    /// - Parameter scenario: The scenario to simulate. Defaults to `.ok()`.
    init(scenario: MockUserScenario = .ok()) {
        self.scenario = scenario
    }

    /// Simulates fetching a user by id.
    ///
    /// - Parameter id: The identifier to look up in the mock catalog.
    /// - Returns: A `User` when the scenario is `.ok`.
    /// - Throws: An error when the scenario is `.notFound`.
    /// - Important: A small delay is applied to emulate network latency.
    func fetchUser(id: Int) async throws -> User {
        switch scenario {
        case .ok(let delay):
            try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            // Lookup by id; fall back to the current user for stability in demos.
            return MockData.users.first(where: { $0.id == id }) ?? MockData.currentUser

        case .notFound(let delay):
            try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            struct NotFound: Error {}
            throw NotFound()
        }
    }
}
