//
//  ExampleAppTests.swift
//  ExampleAppTests
//
//  Created by Douglas Figueirôa on 15/10/25.
//

import Testing
@testable import AsyncAwaitDemo
import SharedNetworking

import Combine
@testable import CombineDemo

// MARK: - Async/await (ViewModel) tests

/// A tiny stub conforming to `AsyncUserServicing` that avoids networking.
final class AsyncUserServiceStub: AsyncUserServicing {
    let user: User
    init(user: User) { self.user = user }
    func fetchUser(id: Int) async throws -> User { user }
}

/// Tests covering the happy path of `AsyncUserViewModel`.
/// The test runs on the **MainActor** because the ViewModel is `@MainActor`.
struct AsyncAwaitViewModelTests {

    @MainActor
    @Test
    func loadUser_setsUserAndStopsLoading() async throws {
        // Arrange
        let expected = User(id: 1, name: "Jane", email: "jane@example.com")
        let service  = AsyncUserServiceStub(user: expected)
        let vm       = AsyncUserViewModel(service: service)

        // Act
        vm.loadUser(id: 1) // Invokes the internal Task on the MainActor.
        try await Task.sleep(nanoseconds: 150_000_000) // Allow async work to finish.

        // Assert
        #expect(vm.user == expected)
        #expect(vm.isLoading == false)
        #expect(vm.errorMessage == nil)
    }
}

// MARK: - Combine (ViewModel) tests

/// A stub conforming to `CombineSearchServicing` that returns deterministic results.
struct CombineSearchServiceStub: CombineSearchServicing {
    func searchPublisher(query: String) -> AnyPublisher<[String], Never> {
        Just(query.isEmpty ? [] : ["\(query)-1", "\(query)-2"])
            .eraseToAnyPublisher()
    }
}

/// Tests the debounced search flow of `CombineSearchViewModel`.
/// We wait slightly longer than the configured debounce to assert results.
struct CombineViewModelTests {

    @Test
    func typingQuery_updatesResults_afterDebounce() async throws {
        // Arrange
        let vm = CombineSearchViewModel(service: CombineSearchServiceStub())

        // Act
        vm.query = "ios"
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5s > 300ms debounce

        // Assert
        #expect(vm.results == ["ios-1", "ios-2"])
    }
}
