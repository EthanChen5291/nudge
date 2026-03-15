import SwiftUI

// MARK: - ContentView
// The main screen. Owns the local animation state and delegates all
// Live Activity updates to `EmoteActivityManager`.
//
// Data flow:
// ──────────
//  1. User taps an emoji button  →  `sendEmote(_:)` is called.
//  2. Local `@State` is updated  →  `EmoteIslandView` animates (in-app preview).
//  3. `EmoteActivityManager.sendEmote` is called  →  Dynamic Island updates.
//  4. After 2.5 s, both the local state and the Live Activity are reset to idle.
//
//  Deep-link path (emoji buttons inside the expanded Dynamic Island):
//  ──────────────────────────────────────────────────────────────────
//  The expanded island emoji picker fires `nudge://send-emote/<emoji>` links.
//  `.onOpenURL` intercepts them and calls `sendEmote(_:)` so both the in-app
//  view and the Live Activity stay synchronised.

struct ContentView: View {

    // Local state drives the in-app island animation.
    @State private var currentEmote: String?

    // The palette shown in the main-screen button bar.
    private let emotes = ["👋", "❤️", "😂", "🔥", "👏"]

    var body: some View {
        ZStack {
            // ── Full-screen gradient background ──
            LinearGradient(
                colors: [
                    Color(red: 0.07, green: 0.07, blue: 0.12),
                    Color(red: 0.12, green: 0.10, blue: 0.20)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // ── Simulated Dynamic Island pill ──
                EmoteIslandView(currentEmote: currentEmote)
                    .padding(.top, 8)

                Spacer()

                // ── Instructional label ──
                Text("Tap an emote to nudge")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.bottom, 12)

                // ── Emote button bar ──
                HStack(spacing: 20) {
                    ForEach(emotes, id: \.self) { emote in
                        Button {
                            sendEmote(emote)
                        } label: {
                            Text(emote)
                                .font(.system(size: 36))
                                .frame(width: 56, height: 56)
                                .background(Circle().fill(.white.opacity(0.08)))
                        }
                        .disabled(currentEmote != nil)
                        .opacity(currentEmote != nil ? 0.4 : 1)
                    }
                }
                .padding()
                .padding(.bottom, 20)
            }
        }
        // ── Start the Live Activity when the app appears ──
        .task {
            EmoteActivityManager.shared.startActivity()
        }
        // ── Handle deep links fired by the expanded Dynamic Island emoji picker ──
        // URL format:  nudge://send-emote/<percent-encoded-emoji>
        // Example:     nudge://send-emote/%F0%9F%94%A5   →  🔥
        .onOpenURL { url in
            guard
                url.scheme == "nudge",
                url.host   == "send-emote",
                let rawEmoji = url.pathComponents.last,
                let emoji    = rawEmoji.removingPercentEncoding
            else { return }

            sendEmote(emoji)
        }
    }

    // MARK: - Emote Logic

    /// Sends an emote locally (spring animation) **and** pushes it to the
    /// Live Activity so the real Dynamic Island reflects the same state.
    private func sendEmote(_ emote: String) {
        // 1. Animate the in-app island pill.
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
            currentEmote = emote
        }

        // 2. Push the update to ActivityKit (Dynamic Island + Lock Screen).
        EmoteActivityManager.shared.sendEmote(emote)

        // 3. Schedule the dismiss — EmoteActivityManager handles its own timer,
        //    so we only need to clear the local @State here.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                currentEmote = nil
            }
        }
    }
}
