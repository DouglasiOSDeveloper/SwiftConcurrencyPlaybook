//
//  MockData.swift
//  ExampleApp
//

import Foundation
import SharedNetworking

/// Centralized catalog of **mock fixtures** used by the example app.
///
/// This type provides:
/// - A small set of `User` fixtures
/// - A lightweight "knowledge base" to feed search results
/// - A synonym table to expand queries
/// - A deterministic scoring + tie-breaking strategy
/// - Simple pagination (offset/limit)
///
/// The goal is to keep demos **repeatable**, **offline** and **fast**,
/// while still being realistic enough for UI and state demonstrations.
enum MockData {

    // MARK: - Users (fixtures)

    /// The user considered the "current" one for fallbacks and quick demos.
    static let currentUser = User(id: 1, name: "Douglas Figueirôa", email: "figueiroadouglas@gmail.com")

    /// A small, stable list of users for lookups by id.
    static let users: [User] = [
        currentUser, // id: 1 (Douglas Figueirôa)
        User(id: 2,  name: "Jane Appleseed",      email: "jane@apple.com"),
        User(id: 3,  name: "John Developer",      email: "john@dev.io"),
        User(id: 4,  name: "Ava Swift",           email: "ava@swiftlang.dev"),
        User(id: 5,  name: "Liam Combine",        email: "liam@reactive.app"),
        User(id: 6,  name: "Mia UIKit",           email: "mia@uikitlabs.io"),
        User(id: 7, name: "Recruit Me",   email: "looking.for@iOSJob.com"),
        User(id: 8,  name: "Noah SwiftUI",        email: "noah@swiftui.design"),
        User(id: 9,  name: "Olivia Concurrency",  email: "olivia@asyncawait.dev"),
        User(id: 10,  name: "Ethan Instruments",   email: "ethan@perf.tools"),
        User(id: 11, name: "Sophia Testable",     email: "sophia@unittesting.dev"),
        User(id: 12, name: "Mason Actor",         email: "mason@actors.run"),
        User(id: 13, name: "Isabella Decoder",    email: "isabella@jsondecode.io"),
        User(id: 14, name: "Lucas Coordinator",   email: "lucas@mvvmc.dev"),
    ]

    // MARK: - Knowledge base (search corpus)

    /// A compact corpus used to produce predictable search results.
    /// Items are simple strings to keep the demo focused on concurrency and composition.
    private static let corpus: [String] = [
        // Swift
        "swift fundamentals",
        "swift optionals guide",
        "swift value vs reference types",
        "swift extensions and protocol-oriented programming",
        "swift error handling best practices",

        // iOS
        "ios app lifecycle modern",
        "ios scene delegate tips",
        "ios accessibility voiceover dynamic type",

        // Concurrency
        "concurrency async await patterns",
        "concurrency structured cancellation examples",
        "concurrency actors and mainactor rules",

        // Combine
        "combine basics publishers and subscribers",
        "combine debounce throttle retry",
        "combine memory management with AnyCancellable",

        // Architecture
        "architecture mvvm c coordinators navigation",
        "architecture dependency injection in swift",
        "architecture modular networking layer",

        // Testing
        "testing xctest tips",
        "testing async tests with expectations",
        "testing view models with stubs and fakes",

        // UIKit
        "uikit tableview diffable datasource",
        "uikit compositional layout quickstart",
        "uikit textfield delegate patterns",

        // SwiftUI
        "swiftui state management",
        "swiftui navigation stack",
        "swiftui performance tips and lazy stacks"
    ]

    /// Synonyms by "topic" to expand short queries (e.g. `combine` → `publisher`, `subscriber`).
    private static let synonyms: [String: [String]] = [
        "swift": ["swift", "swiftlang"],
        "ios": ["ios", "iphone", "ipad"],
        "concurrency": ["concurrency", "async", "await", "actors"],
        "combine": ["combine", "publisher", "subscriber", "cancellable"],
        "architecture": ["architecture", "mvvm", "coordinator", "di", "injection"],
        "testing": ["testing", "xctest", "unit test", "mock", "stub", "fake"],
        "uikit": ["uikit", "ui", "textfield", "tableview", "collectionview"],
        "swiftui": ["swiftui", "state", "navigation"]
    ]

    // MARK: - Public API (search)

    /// Returns a **deterministic** list of mock search results for a given query.
    ///
    /// The algorithm:
    /// 1. Normalizes the query to lowercase and trims whitespace.
    /// 2. Expands synonyms if the query matches a known topic (e.g. `"combine"`).
    /// 3. Scores each corpus item:
    ///    - `+3` if it **starts with** a term
    ///    - `+1` if it **contains** a term
    /// 4. Sorts by descending score; ties are resolved with a deterministic hash shuffle.
    /// 5. Applies simple pagination via `offset` and `limit`.
    ///
    /// - Parameters:
    ///   - rawQuery: The user query. Empty queries return `[]`.
    ///   - offset: Starting index for pagination. Defaults to `0`.
    ///   - limit: Maximum number of items to return. Defaults to `10`.
    /// - Returns: A slice of sorted results matching the query intent.
    static func searchResults(
        for rawQuery: String,
        offset: Int = 0,
        limit: Int = 10
    ) -> [String] {
        let q = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return [] }

        // Expand to synonyms when query matches a known topic; otherwise split by whitespace.
        let expandedTerms: [String] = {
            if let syns = synonyms[q] { return syns }
            return q.split(separator: " ").map(String.init)
        }()

        // Score the corpus.
        var scored: [(text: String, score: Int)] = []
        for item in corpus {
            var s = 0
            for term in expandedTerms {
                if item.hasPrefix(term) { s += 3 }
                else if item.contains(term) { s += 1 }
            }
            if s > 0 { scored.append((item, s)) }
        }

        // Sort by score; break ties deterministically to avoid a “dead” UI.
        let seed = deterministicSeed(from: q)
        let sorted = scored
            .sorted { lhs, rhs in
                if lhs.score != rhs.score { return lhs.score > rhs.score }
                // tie-break: xor with seed over djb2 hashes to “shuffle” ties
                return djb2(lhs.text) ^ seed < djb2(rhs.text) ^ seed
            }
            .map(\.text)

        // Paginate.
        let start = max(0, min(offset, sorted.count))
        let end   = max(start, min(sorted.count, start + limit))
        return Array(sorted[start..<end])
    }

    // MARK: - Deterministic helpers

    /// Converts a string hash into a positive `UInt64` seed.
    private static func deterministicSeed(from s: String) -> UInt64 {
        UInt64(abs(s.hashValue))
    }

    /// Simple djb2 hash (public domain) for stable tie-breaking.
    private static func djb2(_ s: String) -> UInt64 {
        var hash: UInt64 = 5381
        for c in s.utf8 { hash = ((hash << 5) &+ hash) &+ UInt64(c) }
        return hash
    }
}
