// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "WritifyMac",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "WritifyMac", targets: ["WritifyMac"]),
    ],
    targets: [
        .executableTarget(
            name: "WritifyMac",
            path: "WritifyMac",
            resources: [
                .copy("Resources/ar-en.json"),
            ]
        ),
    ]
)
