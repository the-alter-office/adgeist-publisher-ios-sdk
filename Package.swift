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
            url: "https://github.com/the-alter-office/adgeist-publisher-ios-sdk/releases/download/1.1.0-beta.3/AdgeistKit.xcframework.zip",
            checksum: "6fd72c9ed5fd67128f55a39d67d3aec0ffc0130ce90f032232177708f0db6740"
        )
    ]
)
