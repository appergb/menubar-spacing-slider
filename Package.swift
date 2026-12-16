// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MenuBarSpacingSlider",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "MenuBarSpacingSlider",
            targets: ["MenuBarSpacingSlider"]
        )
    ],
    targets: [
        .executableTarget(
            name: "MenuBarSpacingSlider",
            path: "Sources/MenuBarSpacingSlider"
        )
    ]
)
