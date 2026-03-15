import ActivityKit
import Foundation

// MARK: - EmoteAttributes
// Conforms to ActivityKit's `ActivityAttributes` protocol, which splits the
// activity's data into two buckets:
//
//  • Static attributes (outer struct)  — set once at `Activity.request(...)` time,
//    never change while the activity is alive.
//  • ContentState (nested struct)      — pushed repeatedly to update the Dynamic
//    Island and Lock Screen UI in real time.
//
// NOTE: This file must be added to **both** the main-app target and the
//       NudgeWidgetExtension target in Xcode so both binaries share the type.
struct EmoteAttributes: ActivityAttributes {

    // MARK: - ContentState  (dynamic / updatable)
    public struct ContentState: Codable, Hashable {

        /// The emoji currently displayed in the island.
        /// `nil` → idle (no emote, island shows the logo).
        var currentEmote: String?

        /// `true` while the island is in "send-mode" (expanded emoji picker).
        /// The system controls *when* the expanded region is visible (long-press),
        /// but this flag lets us drive different content inside that region.
        var isExpanded: Bool

        // Convenience factory for the idle / reset state.
        static let idle = ContentState(currentEmote: nil, isExpanded: false)
    }

    // MARK: - Static Attributes  (set once)

    /// Display name shown in the expanded Dynamic Island header.
    var senderName: String
}
