import Foundation
import SharedNetworking

/// A `@MainActor` ViewModel that orchestrates a one-shot user load using `async/await`.
///
/// Responsibilities:
/// - Exposes UI-friendly state: `user`, `isLoading`, `errorMessage`.
/// - Serializes updates on the **main thread** (via `@MainActor`).
/// - Owns the service dependency (injectable for tests/mocks).
///
/// Usage:
/// ```swift
/// // In SwiftUI:
/// @StateObject var vm = AsyncUserViewModel()
/// vm.loadUser(id: 42)
/// ```
///
/// Testing:
/// - Inject an `AsyncUserServicing` stub to avoid networking.
/// - Because the type is `@MainActor`, test methods should run on MainActor too.
@MainActor
public final class AsyncUserViewModel: ObservableObject {

    // MARK: - Dependencies

    private let service: AsyncUserServicing

    // MARK: - Published UI state

    /// The most recently loaded user, if any.
    @Published public private(set) var user: User?

    /// Indicates whether a load operation is currently in flight.
    @Published public private(set) var isLoading = false

    /// A user-visible error message for simple demos (apps may model richer errors).
    @Published public private(set) var errorMessage: String?

    // MARK: - Init

    /// Creates a ViewModel with an optional service (defaults to `AsyncUserService`).
    public init(service: AsyncUserServicing = AsyncUserService()) {
        self.service = service
    }

    // MARK: - Intent

    /// Loads a user by id and updates UI state.
    ///
    /// - Parameter id: The desired user identifier (defaults to `1` for demos).
    /// - Important: This method starts an internal `Task` and returns immediately.
    ///   Cancellation bubbles automatically if the enclosing task is cancelled.
    public func loadUser(id: Int = 1) {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let u = try await service.fetchUser(id: id)
                self.user = u
            } catch {
                self.errorMessage = "Failed to load user."
            }
            self.isLoading = false
        }
    }
}
