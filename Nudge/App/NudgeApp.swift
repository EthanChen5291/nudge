import SwiftUI

// MARK: - App Entry Point
// `@main` tells the Swift compiler this is the application's entry point.
// At launch the runtime calls `NudgeApp.main()`, which boots the SwiftUI
// app lifecycle and presents the first `Scene`.
//
// `WindowGroup` provides the standard single-window scene on iOS.
// On iPad and macOS it also supports multi-window, but for this prototype
// we only care about the single iPhone window.

@main
struct NudgeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                // Force dark appearance so the black island pill blends
                // seamlessly with the status bar area, matching the look
                // of the real Dynamic Island on hardware.
                .preferredColorScheme(.dark)
        }
    }
}
