// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "AdgeistKit",
    platforms: [
        .iOS("15.6")
    ],
    products: [
        .library(
            name: "AdgeistKit",
            targets: ["AdgeistKit"]
        )
    ],
    targets: [
        .binaryTarget(
            name: "AdgeistKit",
            url: "https://github.com/the-alter-office/adgeist-publisher-ios-sdk/releases/download/1.1.0-beta.7/AdgeistKit.xcframework.zip",
            checksum: "59d87a834736aff5067568daaaef50f40e793f4a1f000bd6e843beface7c522f"
        )
    ]
)
