import SwiftUI

// MARK: - ContentView
// The main screen that composes the Dynamic Island simulation and the
// emote button bar at the bottom.
//
// How state drives the view:
// ──────────────────────────
// `ContentView` owns a single `@State` property (`state`) of type
// `EmoteAttributes.ContentState`. This is the **source of truth**.
//
// • Tapping a button calls `sendEmote(_:)` which sets `state.currentEmote`.
// • SwiftUI detects the mutation and re-renders the view tree.
// • `EmoteIslandView` receives the new `currentEmote` and transitions
//   from idle → active (or vice versa) with spring animations.
// • After 2.5 seconds a scheduled closure clears `currentEmote` back to nil,
//   triggering another re-render that contracts the island.
//
// This one-way data flow (State → View) keeps the UI predictable and
// eliminates manual synchronisation bugs.

struct ContentView: View {
    // `@State` makes `state` a source of truth owned by this view.
    // Any mutation triggers a view update, which flows the new
    // `currentEmote` down into `EmoteIslandView`.
    @State private var state = EmoteAttributes.ContentState(currentEmote: nil)

    // The palette of emotes the user can tap to "send".
    private let emotes = ["👋", "❤️", "😂", "🔥", "👏"]

    var body: some View {
        ZStack {
            // Full-screen gradient background.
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
                // ── Dynamic Island (pinned near the top) ──
                EmoteIslandView(currentEmote: state.currentEmote)
                    // `.padding(.top, 8)` — adds 8 points of space above the
                    // island so it sits just below the status bar, mimicking
                    // the real Dynamic Island's position on hardware.
                    .padding(.top, 8)

                Spacer()

                // ── Instructional label ──
                Text("Tap an emote to nudge")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.5))
                    // `.padding(.bottom, 12)` — pushes the label 12pt above
                    // the button row for visual breathing room.
                    .padding(.bottom, 12)

                // ── Emote button bar ──
                HStack(spacing: 20) {
                    ForEach(emotes, id: \.self) { emote in
                        Button {
                            sendEmote(emote)
                        } label: {
                            Text(emote)
                                // `.font(.system(size: 36))` — sizes each emoji
                                // to 36pt, making buttons easily tappable.
                                .font(.system(size: 36))
                                // `.frame(width:height:)` — gives every button
                                // a consistent 56×56pt tap target regardless
                                // of the emoji's intrinsic size.
                                .frame(width: 56, height: 56)
                                .background(
                                    Circle()
                                        .fill(.white.opacity(0.08))
                                )
                        }
                        // Disable while an emote is already playing to prevent
                        // overlapping animations / timer conflicts.
                        .disabled(state.currentEmote != nil)
                        .opacity(state.currentEmote != nil ? 0.4 : 1)
                    }
                }
                // `.padding()` — adds the system-default inset (16pt) on all
                // four sides, keeping buttons away from screen edges.
                .padding()
                // `.padding(.bottom, 20)` — extra bottom spacing so the row
                // clears the home indicator on notched/island devices.
                .padding(.bottom, 20)
            }
        }
    }

    // MARK: - Emote Logic
    // Simulates "sending" an emote locally (no networking):
    //  1. Set `state.currentEmote` → island expands (animated by SwiftUI).
    //  2. After 2.5 seconds, clear it → island contracts back to idle.
    //
    // Because `state` is `@State`, each mutation triggers a re-render,
    // and the `.animation` modifier on `EmoteIslandView` interpolates
    // the transition automatically.
    private func sendEmote(_ emote: String) {
        // `withAnimation` wraps the state change in an explicit animation
        // transaction, ensuring SwiftUI animates the resulting view diff
        // even if the implicit `.animation` modifier weren't present.
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
            state.currentEmote = emote
        }

        // Schedule the dismiss after 2.5 seconds.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                state.currentEmote = nil
            }
        }
    }
}
