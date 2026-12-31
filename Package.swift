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
            url: "https://github.com/the-alter-office/adgeist-publisher-ios-sdk/releases/download/1.5.0/AdgeistKit.xcframework.zip",
            checksum: "018e846e0604ae1d61465124c444e80696b9fa9293ff0ba8ee84f0c71521c500"
        )
    ]
)
