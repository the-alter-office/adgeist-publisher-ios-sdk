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
            url: "https://github.com/the-alter-office/adgeist-publisher-ios-sdk/releases/download/1.5.0-beta.1/AdgeistKit.xcframework.zip",
            checksum: "775e4178e5d65fb529bb51194c8096d404ee1156a4e6c2ac072af6ae9fc61932"
        )
    ]
)
