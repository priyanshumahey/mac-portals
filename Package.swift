// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Portals",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Portals",
            path: "Sources/Portals",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
