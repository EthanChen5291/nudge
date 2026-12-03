# Nudge

**Emoji "nudges" in the iPhone Dynamic Island.**

Nudge is a SwiftUI prototype for wordless check-ins: tap an emote and it pops into the Dynamic Island and Lock Screen for 2.5 seconds, then settles back to idle. Long-press the island for an emoji row of its own; each tap there hands off to the app, which sends it.

> **Status:** prototype. Emotes are shown on your own device only. Sending them to another person isn't built yet.

## How it works

| Piece | File | What it does |
|---|---|---|
| Live Activity model | [`EmoteAttributes.swift`](Nudge/Models/EmoteAttributes.swift) | `ActivityAttributes` with the sender name (static) and the current emote (`ContentState`) |
| Activity manager | [`EmoteActivityManager.swift`](Nudge/Models/EmoteActivityManager.swift) | Starts one local Live Activity on launch, pushes an emote, clears it after 2.5 s, ends it on exit |
| App UI | [`ContentView.swift`](Nudge/Views/ContentView.swift), [`EmoteIslandView.swift`](Nudge/Views/EmoteIslandView.swift) | Emote buttons plus an in-app island preview that springs open in step with the real one |
| Dynamic Island + Lock Screen | [`EmoteLiveActivity.swift`](NudgeWidgetExtension/EmoteLiveActivity.swift) | Compact, minimal, expanded and Lock Screen layouts. The expanded view has an emoji picker |
| Island → app | `nudge://send-emote/<emoji>` | Each picker button is a `Link`. `ContentView.onOpenURL` receives it and sends the emote |

Updates are local ActivityKit calls (`pushType: nil`), so no server or APNs setup is needed.

## Requirements

- Xcode 15+ and Swift 5.9
- An iPhone with a Dynamic Island (iPhone 14 Pro or later) on iOS 16.1+, or an iPhone 14 Pro (or later) simulator
- Live Activities enabled for the app (Settings → Nudge → Live Activities)

## Running it

`Package.swift` describes the app sources only. ActivityKit is iOS-only, so `swift build` on a Mac won't compile it. To run it on an iPhone:

1. In Xcode, create an iOS App target and add `Nudge/` to it.
2. Add a **Widget Extension** target with Live Activities enabled, and add `NudgeWidgetExtension/` to it.
3. Give `Nudge/Models/EmoteAttributes.swift` membership in both targets.
4. In the app's Info.plist, set `NSSupportsLiveActivities` to `YES` and register the `nudge` URL scheme.
5. Run on a Dynamic Island device and tap an emote.

## License

[MIT](LICENSE)
