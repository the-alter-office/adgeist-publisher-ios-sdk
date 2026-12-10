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
            url: "https://github.com/the-alter-office/adgeist-publisher-ios-sdk/releases/download/1.1.0-beta.1/AdgeistKit.xcframework.zip",
            checksum: "04d21288b47cd3dcacec108a01120ee8e1a8dcd852b264224d8fc68c57070939"
        )
    ]
)
