import ActivityKit
import WidgetKit
import SwiftUI

// MARK: - EmoteLiveActivity
// Defines the complete UI for the Nudge Live Activity across all surfaces:
//
//  ┌─────────────────────────────────────────────────────┐
//  │  Surface               │  View                      │
//  ├─────────────────────────────────────────────────────┤
//  │  Lock Screen / Banner  │  LockScreenBannerView       │
//  │  Compact Leading       │  App logo                  │
//  │  Compact Trailing      │  Current emoji (if any)    │
//  │  Minimal               │  App logo                  │
//  │  Expanded (long-press) │  Logo + emoji picker row   │
//  └─────────────────────────────────────────────────────┘
//
// NOTE: `EmoteAttributes` must be in the widget extension's target membership.
//       In Xcode → select EmoteAttributes.swift → File Inspector →
//       enable "NudgeWidgetExtension" under Target Membership.

struct EmoteLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: EmoteAttributes.self) { context in

            // ── Lock Screen / Notification Banner ──
            LockScreenBannerView(context: context)

        } dynamicIsland: { context in

            DynamicIsland {

                // ── Expanded region (appears on long-press) ──
                // Leading: app logo
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "face.smiling")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .padding(.leading, 8)
                }

                // Center: current emote or sender name
                DynamicIslandExpandedRegion(.center) {
                    ExpandedCenterView(context: context)
                }

                // Trailing: reserved (leave empty for now)
                DynamicIslandExpandedRegion(.trailing) { }

                // Bottom: horizontal emoji picker row
                DynamicIslandExpandedRegion(.bottom) {
                    EmojiPickerRow()
                        .padding(.bottom, 4)
                }

            } compactLeading: {

                // ── Compact Leading: app logo ──
                Image(systemName: "face.smiling")
                    .foregroundStyle(.white)

            } compactTrailing: {

                // ── Compact Trailing: current emoji (if any) ──
                if let emote = context.state.currentEmote {
                    Text(emote)
                        .font(.system(size: 16))
                        .transition(.scale.combined(with: .opacity))
                }

            } minimal: {

                // ── Minimal: logo only ──
                Image(systemName: "face.smiling")
                    .foregroundStyle(.white)

            }
            .widgetURL(URL(string: "nudge://open"))
            .keylineTint(.white)
        }
    }
}

// MARK: - Lock Screen / Banner UI
private struct LockScreenBannerView: View {
    let context: ActivityViewContext<EmoteAttributes>

    var body: some View {
        HStack(spacing: 16) {
            // App logo
            Image(systemName: "face.smiling")
                .font(.largeTitle)
                .foregroundStyle(.white)

            VStack(alignment: .leading, spacing: 2) {
                Text(context.attributes.senderName)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))

                if let emote = context.state.currentEmote {
                    Text(emote)
                        .font(.system(size: 40))
                        .transition(.scale.combined(with: .opacity))
                } else {
                    Text("Ready to nudge")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                }
            }

            Spacer()
        }
        .padding()
        .activityBackgroundTint(.black)
        .activitySystemActionForegroundColor(.white)
    }
}

// MARK: - Expanded Center Content
private struct ExpandedCenterView: View {
    let context: ActivityViewContext<EmoteAttributes>

    var body: some View {
        if let emote = context.state.currentEmote {
            Text(emote)
                .font(.system(size: 28))
                .transition(.scale.combined(with: .opacity))
        } else {
            Text(context.attributes.senderName)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.7))
        }
    }
}

// MARK: - Expanded Emoji Picker Row
// Each button is a `Link` that fires a custom URL scheme into the host app.
// The app's `.onOpenURL` modifier in ContentView catches these and calls
// `EmoteActivityManager.shared.sendEmote(_:)`.
//
// URL format:  nudge://send-emote/<percent-encoded-emoji>
// Example:     nudge://send-emote/%F0%9F94%A5   →   🔥
private struct EmojiPickerRow: View {

    private let emotes: [(emoji: String, label: String)] = [
        ("😂", "lol"),
        ("❤️", "love"),
        ("🔥", "fire"),
        ("😎", "cool"),
    ]

    var body: some View {
        HStack(spacing: 16) {
            ForEach(emotes, id: \.emoji) { item in
                // `Link` opens the host app via the URL scheme.
                // WidgetKit renders `Link` as a tappable button.
                Link(destination: sendEmoteURL(item.emoji)) {
                    Text(item.emoji)
                        .font(.system(size: 26))
                        .frame(width: 48, height: 48)
                        .background(
                            Circle().fill(.white.opacity(0.12))
                        )
                }
            }
        }
    }

    /// Builds a `nudge://send-emote/<emoji>` URL, percent-encoding the emoji
    /// so it survives the URL parser.
    private func sendEmoteURL(_ emoji: String) -> URL {
        let encoded = emoji.addingPercentEncoding(
            withAllowedCharacters: .urlPathAllowed
        ) ?? emoji
        // Force-unwrap is safe here: the scheme and host are hardcoded literals.
        return URL(string: "nudge://send-emote/\(encoded)")!
    }
}
