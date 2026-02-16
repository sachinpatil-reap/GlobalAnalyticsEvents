
// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "GlobalAnalyticsKit",
    platforms: [
        .iOS(.v14)
    ],
    products: [
        .library(
            name: "GlobalAnalyticsKit",
            targets: ["GlobalAnalyticsKit"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/firebase/firebase-ios-sdk.git",
            from: "10.0.0"
        )
    ],
    targets: [
        .target(
            name: "GlobalAnalyticsKit",
            dependencies: [
                .product(
                    name: "FirebaseAnalytics",
                    package: "firebase-ios-sdk"
                )
            ]
        ),
        .testTarget(
            name: "GlobalAnalyticsKitTests",
            dependencies: ["GlobalAnalyticsKit"]
        ),
    ]
)
