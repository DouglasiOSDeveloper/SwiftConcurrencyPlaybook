//
//  AsyncAwaitExampleView.swift
//  ExampleApp
//
//  Created by Douglas Figueirôa on 15/10/25.
//

import SwiftUI
import AsyncAwaitDemo

/// A simple screen that demonstrates `async/await` with a ViewModel (`AsyncUserViewModel`)
/// using a **mocked service**. It intentionally runs **entirely offline**, so you can
/// showcase loading, success and error states without any network dependency.
///
/// - UX:
///   - Shows a loading spinner while fetching.
///   - Renders the loaded user (name, email, id) on success.
///   - Displays an error message when the underlying service throws.
///   - The primary button loads a **random** user from `MockData.users`.
///
/// - Notes:
///   - The ViewModel is created with `AsyncUserServiceMock(.ok(delay: 0.2))`.
///     Switch the mock scenario (e.g. `.notFound`) to demo failure flows.
///   - Keep business logic in the ViewModel; the View only **binds state** and **invokes intents**.
struct AsyncAwaitExampleView: View {

    /// ViewModel responsible for orchestrating the `async/await` fetch flow.
    /// Injects a mock service so the example remains deterministic and fast.
    @StateObject private var vm = AsyncUserViewModel(
        service: AsyncUserServiceMock(scenario: .ok(delay: 0.2))
    )

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {

                // MARK: - Content States

                if vm.isLoading {
                    ProgressView("Loading user…")
                } else if let u = vm.user {
                    VStack(spacing: 8) {
                        Text(u.name).font(.title2).bold()
                        Text(u.email).foregroundColor(.secondary)
                        Text("ID: \(u.id)").foregroundColor(.secondary)
                    }
                } else if let err = vm.errorMessage {
                    Text(err).foregroundColor(.red)
                } else {
                    Text("Tap the button to load a user.")
                        .foregroundColor(.secondary)
                }

                // MARK: - Primary Action

                Button("Load Random User") {
                    // Choose a valid id from the mock catalog to guarantee a hit.
                    let randomId = MockData.users.map(\.id).randomElement() ?? MockData.currentUser.id
                    vm.loadUser(id: randomId)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("async/await")
        }
    }
}

#Preview {
    AsyncAwaitExampleView()
}
