import Foundation

// MARK: - EmoteAttributes
// `EmoteAttributes` defines the data model for our Dynamic Island emote feature.
//
// In a real Live Activity, this struct would conform to `ActivityAttributes` from
// the ActivityKit framework, which requires a nested `ContentState` type to
// represent the dynamic, updatable portion of the activity. Here we mirror that
// pattern so the code is structured for an easy migration to real Live Activities
// later — but for now it's a plain Swift struct with no framework dependency.
struct EmoteAttributes {

    // MARK: ContentState
    // `ContentState` represents the *changing* portion of the island's data.
    //
    // In ActivityKit you push `ContentState` updates to a running Live Activity
    // and the system re-renders the Dynamic Island with the new values.
    // In our prototype the same idea applies: when `currentEmote` changes,
    // SwiftUI detects the state mutation and re-renders `EmoteIslandView`.
    struct ContentState {
        // `nil`  → idle (no emote playing, island shows the default icon).
        // non-nil → the emoji string currently displayed in the expanded island.
        var currentEmote: String?
    }
}
