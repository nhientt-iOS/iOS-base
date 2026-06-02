// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Features",
    platforms: [
        .iOS(.v17), .macOS(.v14),
    ],
    products: [
        .singleTargetLibrary("AppFeature"),
        .singleTargetLibrary("OnboardingFeature"),
        .singleTargetLibrary("HomeFeature"),
        .singleTargetLibrary("SettingsFeature"),
        .singleTargetLibrary("AppSchemas"),
        .singleTargetLibrary("UIComponents"),
        .singleTargetLibrary("SharedResources"),
    ],
    dependencies: [
        .package(
            url: "https://github.com/pointfreeco/swift-composable-architecture.git",
            branch: "main"
        ),
        .package(
            url: "https://github.com/pointfreeco/sqlite-data",
            from: "1.0.0"
        ),
        .package(
            url: "https://github.com/mahainc/HapticClient.git",
            exact: "0.1.0"
        ),
        .package(
            url: "https://github.com/mahainc/PhotoGalleryClient.git",
            exact: "0.1.0"
        ),
    ],
    targets: [
        .target(
            name: "AppFeature",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                .product(name: "HapticClientLive", package: "HapticClient"),
                .product(
                    name: "PhotoGalleryClientLive",
                    package: "PhotoGalleryClient",
                    condition: .when(platforms: [.iOS])
                ),
                "AppSchemas",
                "OnboardingFeature",
                "HomeFeature",
                "SettingsFeature",
                "UIComponents",
                "SharedResources",
            ]
        ),
        .target(
            name: "OnboardingFeature",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                .product(name: "HapticClient", package: "HapticClient"),
                "UIComponents",
                "SharedResources",
            ],
            resources: [
                .process("Resources")
            ]
        ),
        .target(
            name: "HomeFeature",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                .product(name: "HapticClient", package: "HapticClient"),
                "UIComponents",
                "SharedResources",
            ],
            resources: [
                .process("Resources")
            ]
        ),
        .target(
            name: "SettingsFeature",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                .product(name: "HapticClient", package: "HapticClient"),
                "SharedResources",
                "UIComponents",
            ]
        ),
        .target(
            name: "AppSchemas",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                .product(name: "SQLiteData", package: "sqlite-data"),
            ]
        ),
        .target(
            name: "UIComponents",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                "AppSchemas",
                "SharedResources",
            ]
        ),
        .target(
            name: "SharedResources",
            resources: [
                .process("Fonts")
            ]
        ),
        .testTarget(
            name: "AppFeatureTests",
            dependencies: [
                "AppFeature",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
    ]
)

extension Product {
    static func singleTargetLibrary(_ name: String) -> Product {
        .library(name: name, targets: [name])
    }
}
