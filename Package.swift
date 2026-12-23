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
            url: "https://github.com/the-alter-office/adgeist-publisher-ios-sdk/releases/download/1.1.0-beta.8/AdgeistKit.xcframework.zip",
            checksum: "38ad2c4923b6f0f281faeaa606b87dd027384580c16df7192f2f050af4ac588e"
        )
    ]
)
