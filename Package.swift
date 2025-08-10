// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "emuFinder",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "OpenEmuInstallerCore",
            targets: ["OpenEmuInstallerCore"]
        ),
        .executable(
            name: "OpenEmuInstallerApp",
            targets: ["OpenEmuInstallerApp"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/scinfu/SwiftSoup.git", from: "2.7.0"),
        .package(url: "https://github.com/weichsel/ZIPFoundation.git", from: "0.9.0")
    ],
    targets: [
        .target(
            name: "OpenEmuInstallerCore",
            dependencies: [
                .product(name: "SwiftSoup", package: "SwiftSoup"),
                .product(name: "ZIPFoundation", package: "ZIPFoundation")
            ],
            path: "Sources"
        ),
        .executableTarget(
            name: "OpenEmuInstallerApp",
            dependencies: ["OpenEmuInstallerCore"],
            path: "App"
        ),
        .testTarget(
            name: "OpenEmuInstallerCoreTests",
            dependencies: ["OpenEmuInstallerCore"],
            path: "Tests"
        )
    ]
)
