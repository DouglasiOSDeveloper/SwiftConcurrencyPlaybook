# SwiftConcurrencyPlaybook

Side-by-side examples of **`async/await`** and **Combine** for common iOS scenarios.  
Clean, minimal, production-style code (MVVM-light), **shared networking**, **offline mocks**, and **unit tests**.

> **Pick the tool that matches your data’s shape:**  
> One-shot request/response → `async/await`  
> Continuous streams over time → **Combine**

---

## Features

- **ExampleApp (SwiftUI, iOS 16+)** with two tabs:
  - **Async**: one-shot user fetch using `async/await`
  - **Combine**: debounced search pipeline using Combine
- **Modularized with SPM**: `SharedNetworking`, `AsyncAwaitDemo`, `CombineDemo`
- **Mocks built-in** (fully offline demos + deterministic results)
- **Tests** for both flows (XCTest & Swift Testing)
- Small, readable codebase designed for teaching and interviews

---

## Requirements

- Xcode **15+**
- Swift **5.9+**
- iOS **16+** (ExampleApp)
- macOS **13+** (to open/run the SPM package)

---

## Project Structure

```
SwiftConcurrencyPlaybook/
├─ README.md
├─ Package.swift
├─ Sources/
│  ├─ SharedNetworking/          # URLSession wrapper + models
│  │  ├─ HTTPClient.swift
│  │  └─ Models.swift
│  ├─ AsyncAwaitDemo/            # Service + ViewModel (async/await)
│  │  ├─ AsyncUserService.swift
│  │  └─ AsyncUserViewModel.swift
│  └─ CombineDemo/               # Service + ViewModel (Combine)
│     ├─ CombineSearchService.swift
│     └─ CombineSearchViewModel.swift
├─ Tests/
│  ├─ AsyncAwaitDemoTests/
│  │  └─ AsyncUserServiceTests.swift
│  └─ CombineDemoTests/
│     └─ CombineSearchViewModelTests.swift
└─ ExampleApp/                   # SwiftUI sample app (two tabs)
   ├─ AsyncAwaitExampleView.swift
   ├─ CombineExampleView.swift
   ├─ RootTabView.swift
   └─ Mocks/                     # Offline mocks used by the app
      ├─ MockData.swift
      ├─ AsyncUserServiceMock.swift
      └─ CombineSearchServiceMock.swift
```

---

## Quick Start

### Option A — Open the ExampleApp (UI)
1. `File → Open…` in Xcode and select the **`ExampleApp`** project (or open the repo root and then the app).
2. Choose an **iOS Simulator** (e.g., iPhone 15).
3. **Run** (⌘R).  
   - **Async** tab → “Load Random User”  
   - **Combine** tab → type to search (debounce pipeline)

> The app ships with **offline mocks** enabled out of the box.

### Option B — Open as a Swift Package (SPM)
1. `open Package.swift` (or `File → Open…` and select `Package.swift`)
2. Choose the **SwiftConcurrencyPlaybook-Package** scheme.
3. **Build/Test** as usual.

---

## Modules Overview

### SharedNetworking
- `HTTPClient`: tiny `URLSession` wrapper using a `URLSessioning` protocol for testability.
- `Models`: `User`, `SearchResponse`.

### AsyncAwaitDemo
- `AsyncUserService`: fetches a user with `async/await`.
- `AsyncUserViewModel` (`@MainActor`): exposes `user`, `isLoading`, `errorMessage`.

### CombineDemo
- `CombineSearchService`: `URLSession.DataTaskPublisher` → decode → `[String]`, `Failure == Never`.
- `CombineSearchViewModel`: debounced `@Published query` → results.

---

## Mocks (Offline Mode)

The app uses **local mocks** to keep the demo stable and fast:

- `MockData`: small catalog of users + deterministic search corpus (synonyms, scoring, pagination).
- `AsyncUserServiceMock`: `.ok(delay)` or `.notFound(delay)` scenarios.
- `CombineSearchServiceMock`: `.ok(delay)` or `.fails(times, delay)` to demo error→recovery.

**Switch scenarios** directly where the ViewModels are created in the ExampleApp:

```swift
// Async
@StateObject private var vm = AsyncUserViewModel(
    service: AsyncUserServiceMock(scenario: .ok(delay: 0.2))
)

// Combine (fail 2x then succeed)
@StateObject private var vm = CombineSearchViewModel(
    service: CombineSearchServiceMock(scenario: .fails(times: 2, delay: 0.2))
)
```

**Load a random user** (already wired in the Async tab):

```swift
let randomId = MockData.users.map(\.id).randomElement() ?? MockData.currentUser.id
vm.loadUser(id: randomId)
```

---

## Minimal Code Snippets

**async/await – one-shot request**
```swift
let user = try await AsyncUserService().fetchUser(id: 42)
```

**Combine – debounced search**
```swift
$query
  .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
  .removeDuplicates()
  .flatMap { service.searchPublisher(query: $0) }
  .receive(on: RunLoop.main)
  .assign(to: &$results)
```

---

## Testing

- **Package tests**
  - `AsyncUserServiceTests`: decodes `User` with a `URLSessioning` stub
  - `CombineSearchViewModelTests`: pipeline publishes expected results

Run from Xcode (**⌘U**) or CLI:

```bash
swift test
```

> Tip: In Xcode, enable **Gather code coverage** in the scheme’s Test options.

---

## Troubleshooting

- **Product → Test is disabled**: ensure you’re on a scheme that has test targets  
  (e.g., `SwiftConcurrencyPlaybook-Package`) or add a Unit Test bundle to the app scheme.
- **Main actor checker warnings**: tests interacting with `@MainActor` ViewModels should run on the MainActor (annotate the test with `@MainActor`).
- **Network endpoints**: replace `HTTPClient.API` URLs with your own or keep mocks only.

---

## Roadmap (nice-to-have)

- Add **retry/backoff** examples (Combine + async/await)
- Show **structured cancellation** (`withTaskCancellationHandler`)
- Add **pagination** to the Combine VM (`loadMore()`)
- GitHub Actions: `swift test` CI

---

## Screenshots

Place screenshots under `docs/` and reference them here:

- `docs/async.png` – Async tab (loading/success)
- `docs/combine.png` – Combine tab (empty/results)

---

## License

MIT © Douglas Figueirôa

---

## Author

**Douglas Figueirôa** — iOS Developer  
Connect with me on **LinkedIn** and check more iOS content on my feed.
