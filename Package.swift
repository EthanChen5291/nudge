// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Nudge",
    // ActivityKit (Live Activities) requires iOS 16.1+.
    platforms: [.macOS(.v14), .iOS("16.1")],
    targets: [
        .executableTarget(
            name: "Nudge",
            path: "Nudge",
            sources: ["App", "Models", "Views"]
        )
    ]
)
