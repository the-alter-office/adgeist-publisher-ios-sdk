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
            url: "https://github.com/the-alter-office/adgeist-publisher-ios-sdk/releases/download/1.5.0-qa.1/AdgeistKit.xcframework.zip",
            checksum: "5cd89b23066ed32ee10d01fc008f6ffc7656597506268afd01c5ee393dd0e1d7"
        )
    ]
)
