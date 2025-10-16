//
//  CombineExampleView.swift
//  ExampleApp
//
//  Created by Douglas Figueirôa on 15/10/25.
//

import SwiftUI
import CombineDemo

/// A minimal screen that demonstrates **Combine** with debounced search,
/// powered by a **mock Combine service**. This keeps the example **offline**
/// and predictable while still showing reactive composition.
///
/// - UX:
///   - Typing into the search field updates `vm.query`.
///   - The ViewModel debounces input and fetches results from the mock service.
///   - Shows an empty state when there are no results.
///   - Lists results once available.
///
/// - Notes:
///   - The service is configured as `.fails(times: 2, delay: 0.2)` to illustrate
///     failure → recovery. Change to `.ok()` for a fully “happy path” demo.
///   - Keep Combine plumbing inside the ViewModel; the View only binds to `@Published` state.
struct CombineExampleView: View {

    /// ViewModel responsible for the debounced search pipeline.
    /// It uses a mock Combine service so the demo is stable and fast.
    @StateObject private var vm = CombineSearchViewModel(
        service: CombineSearchServiceMock(scenario: .fails(times: 2, delay: 0.2))
    )

    var body: some View {
        NavigationView {
            VStack {

                // MARK: - Search Input

                TextField("Type to search…", text: $vm.query)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)

                // MARK: - Content States

                if vm.results.isEmpty {
                    Spacer()
                    Text("No results yet.")
                        .foregroundColor(.secondary)
                    Spacer()
                } else {
                    List(vm.results, id: \.self) { item in
                        Text(item)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Combine")
        }
    }
}

#Preview {
    CombineExampleView()
}
