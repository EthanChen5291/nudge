import WidgetKit
import SwiftUI

// MARK: - NudgeWidgetBundle
// The entry point for the widget extension target.
//
// `@main` here is separate from the app's `@main` — each binary has its own.
// Adding `EmoteLiveActivity` to the bundle is all that's needed to register
// the Live Activity configuration with WidgetKit.
@main
struct NudgeWidgetBundle: WidgetBundle {
    var body: some Widget {
        EmoteLiveActivity()
    }
}
