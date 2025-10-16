//
//  ContentView.swift
//  ExampleApp
//
//  Created by Douglas Figueirôa on 15/10/25.
//

import SwiftUI

/// The root container of the sample app.
/// Presents two tabs side-by-side so viewers can compare **`async/await`**
/// and **Combine** flows quickly.
///
/// - Tabs:
///   - **Async**: one-shot request with `async/await`
///   - **Combine**: debounced stream with Combine
///
/// - Tip: If you want to add a demo toggle for **Mock vs Live**, this is a great place
///   to inject environment values or `@AppStorage` flags and route to “Live” variants.
struct RootTabView: View {
    var body: some View {
        TabView {
            AsyncAwaitExampleView()
                .tabItem { Label("Async", systemImage: "bolt.fill") }

            CombineExampleView()
                .tabItem { Label("Combine", systemImage: "dot.radiowaves.left.and.right") }
        }
    }
}

#Preview {
    RootTabView()
}
