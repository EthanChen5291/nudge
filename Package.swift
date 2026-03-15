// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Nudge",
    platforms: [.macOS(.v14), .iOS(.v15)],
    targets: [
        .executableTarget(
            name: "Nudge",
            path: "Nudge",
            sources: ["App", "Models", "Views"]
        )
    ]
)
