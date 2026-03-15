import ActivityKit
import Foundation

// MARK: - EmoteActivityManager
// The single point of contact for all Live Activity operations.
//
// Responsibilities:
//  • Start a Live Activity on app launch (`startActivity`).
//  • Push an emote update to the Dynamic Island (`sendEmote`).
//  • Auto-clear the emote after 2.5 seconds (`clearEmote`).
//  • End the activity when the session is over (`endActivity`).
//
// The class is marked `@MainActor` so all property access and
// `Activity` calls happen on the main thread — ActivityKit requires this.
@MainActor
final class EmoteActivityManager {

    // MARK: - Shared Instance
    static let shared = EmoteActivityManager()
    private init() {}

    // MARK: - Private State
    private var currentActivity: Activity<EmoteAttributes>?

    // MARK: - Public API

    /// Requests a new Live Activity from the system.
    ///
    /// - Parameter senderName: Name shown in the expanded Dynamic Island header.
    ///   Defaults to "Me" for local simulation.
    ///
    /// Safe to call on every app launch; any stale activity from a previous
    /// session is ended before requesting a fresh one.
    func startActivity(senderName: String = "Me") {
        // Guard: Live Activities must be enabled in Settings → [App] → Live Activities.
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("[EmoteActivityManager] Live Activities are disabled by the user.")
            return
        }

        // Clean up any stale activity left from a previous session.
        Task { await endActivity() }

        let attributes = EmoteAttributes(senderName: senderName)
        let content    = ActivityContent(state: .idle, staleDate: nil)

        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil   // nil = local-only; no APNs push token needed
            )
            print("[EmoteActivityManager] Activity started — id: \(currentActivity?.id ?? "?")")
        } catch {
            print("[EmoteActivityManager] Failed to start activity: \(error)")
        }
    }

    /// Pushes `emoji` to the Dynamic Island and auto-clears it after 2.5 s.
    ///
    /// Calling this both from the main app (button tap) and from the
    /// deep-link handler (emoji picker inside the expanded Dynamic Island)
    /// keeps both paths in sync.
    func sendEmote(_ emoji: String) {
        guard let activity = currentActivity else {
            print("[EmoteActivityManager] No active activity — call startActivity() first.")
            return
        }

        let newState = EmoteAttributes.ContentState(
            currentEmote: emoji,
            isExpanded: false
        )

        Task {
            await activity.update(ActivityContent(state: newState, staleDate: nil))
            // Auto-dismiss after 2.5 seconds, matching the in-app animation timer.
            try? await Task.sleep(for: .seconds(2.5))
            await clearEmote()
        }
    }

    /// Resets the Live Activity to idle without ending it.
    func clearEmote() async {
        await currentActivity?.update(ActivityContent(state: .idle, staleDate: nil))
    }

    /// Ends the Live Activity and removes it from the Dynamic Island entirely.
    func endActivity() async {
        await currentActivity?.end(
            ActivityContent(state: .idle, staleDate: nil),
            dismissalPolicy: .immediate
        )
        currentActivity = nil
    }
}
