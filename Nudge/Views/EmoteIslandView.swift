import SwiftUI

// MARK: - EmoteIslandView
// The core view that renders the simulated Dynamic Island.
//
// How state drives this view:
// ─────────────────────────────
// The parent passes `currentEmote` (from `EmoteAttributes.ContentState`).
// • When `currentEmote` is **nil** → the island is in its compact/idle state,
//   showing a small SF Symbol face icon.
// • When `currentEmote` is **non-nil** → the island expands and displays the
//   emoji at a larger scale with a spring animation.
//
// SwiftUI's declarative model means we never manually add/remove subviews.
// We simply describe *what* to show for each state, and the framework
// handles the diffing, layout, and animation interpolation.

struct EmoteIslandView: View {
    // The emote string passed down from the parent view.
    // When nil the island shows the idle face icon;
    // when non-nil it scales up to show the emoji.
    let currentEmote: String?

    // Computed flag so we can branch on idle vs active cleanly.
    private var isActive: Bool { currentEmote != nil }

    var body: some View {
        ZStack {
            // ── Idle state: small smiley icon ──
            //
            // `Image(systemName:)` loads an SF Symbol from Apple's built-in
            // icon library — no asset catalog needed.
            //
            // `.font(.title2)` — sets the symbol's optical size to the
            // "title2" text style (~22pt), keeping it compact inside the pill.
            //
            // `.foregroundStyle(.white)` — tints the vector icon white so it
            // contrasts against the black island background.
            //
            // `.opacity` and `.scaleEffect` — cross-fade and shrink the icon
            // out when an emote is active, creating a smooth transition.
            Image(systemName: "face.smiling")
                .font(.title2)
                .foregroundStyle(.white)
                .opacity(isActive ? 0 : 1)
                .scaleEffect(isActive ? 0.3 : 1)

            // ── Active state: large emoji text ──
            //
            // `Text(emote)` renders the emoji string as text.
            //
            // `.font(.system(size: 48))` — sets the font to a fixed 48pt
            // system font so the emoji renders large and prominent inside
            // the expanded pill.
            //
            // `.transition(.scale.combined(with: .opacity))` — when SwiftUI
            // inserts or removes this view (via the `if let`), it applies
            // both a scale and opacity animation simultaneously.
            if let emote = currentEmote {
                Text(emote)
                    .font(.system(size: 48))
                    .transition(.scale.combined(with: .opacity))
            }
        }
        // The pill-shaped container that mimics the Dynamic Island cutout.
        //
        // `.frame(width:height:)` — sets explicit dimensions. The ternary
        // expressions make the pill grow when active and shrink when idle,
        // and SwiftUI animates between the two sizes automatically.
        .frame(
            width: isActive ? 180 : 126,
            height: isActive ? 80 : 40
        )
        .background(
            // `RoundedRectangle(cornerRadius: 24, style: .continuous)` — a
            // superellipse-rounded rect that closely matches Apple's actual
            // Dynamic Island shape. `.fill(.black)` makes it opaque black.
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.black)
                // A subtle drop shadow sells the "floating hardware" look.
                .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
        )
        // `.animation(.spring(response:dampingFraction:))` — attaches an
        // implicit animation to this view. Every time `currentEmote` changes,
        // SwiftUI interpolates *all* animatable properties (frame size, scale,
        // opacity) using a spring curve for a bouncy, organic feel.
        //
        // `response: 0.45` — the spring settles in ~0.45 seconds.
        // `dampingFraction: 0.7` — slightly underdamped for a subtle bounce.
        .animation(
            .spring(response: 0.45, dampingFraction: 0.7),
            value: currentEmote
        )
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        EmoteIslandView(currentEmote: nil)
    }
}
