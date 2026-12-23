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
            url: "https://github.com/the-alter-office/adgeist-publisher-ios-sdk/releases/download/1.1.0-qa.1/AdgeistKit.xcframework.zip",
            checksum: "f31b61ff45ae883f1f0ca8f6a39624997591f5308ac6c0a498f38e5d1f7d5b82"
        )
    ]
)
