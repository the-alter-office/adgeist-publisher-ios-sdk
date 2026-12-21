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
            url: "https://github.com/the-alter-office/adgeist-publisher-ios-sdk/releases/download/1.1.0-beta.6/AdgeistKit.xcframework.zip",
            checksum: "67e1cf56aa6fcc1f4bc1f4e0e69a7498899e1f04d4265d31756e5ab5e1fc108e"
        )
    ]
)
