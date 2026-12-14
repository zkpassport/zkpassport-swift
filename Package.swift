// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "ZKPassport",
    defaultLocalization: "en",
    platforms: [.iOS("16.4")],
    products: [
        .library(name: "ZKPassport", targets: ["ZKPassport"]),
        // Reads IDs without a chip by camera. Its own library, because Regula's Document Reader adds about 64 MB
        .library(name: "ZKPassportCameraRead", targets: ["ZKPassportCameraRead"]),
    ],
    dependencies: [
        // The App Clip's prover, at the version the clip uses
        .package(url: "https://github.com/Swoir/Swoir", exact: "1.0.0-3"),
        .package(url: "https://github.com/Swoir/Swoirenberg.git", exact: "1.0.0-3"),
        // Regula's Document Reader 9.11, newer than the ZKPassport app's 9.9: its tilt screen shows the user how to tilt
        .package(url: "https://github.com/regulaforensics/DocumentReader-Swift-Package.git", exact: "9.11.7500"),
        .package(url: "https://github.com/regulaforensics/DocumentReaderFullAuth-Swift-Package.git", exact: "9.11.22081"),
    ],
    targets: [
        // The Rust crate zkpassport-mobile and the Swift generated from it (mobile-sdk/scripts/setup-ios.sh)
        .binaryTarget(name: "ZKPassportMobileFFI", url: "https://github.com/zkpassport/zkpassport-packages/releases/download/mobile-sdk-v0.1.2/ZKPassportMobileFFI.xcframework.zip", checksum: "527352f768063faa2833cf2a490b8d5db8a4ece2b002f46e98b658b4b2f3f144"),
        .target(name: "ZKPassportMobile", dependencies: ["ZKPassportMobileFFI"]),
        // Static-libcrypto OpenSSL (mobile-sdk/scripts/build-openssl-ios.sh). Its own names keep it apart from other
        // OpenSSL copies in the app
        .binaryTarget(name: "ZKPassportOpenSSL", url: "https://github.com/zkpassport/zkpassport-packages/releases/download/mobile-sdk-v0.1.2/ZKPassportOpenSSL.xcframework.zip", checksum: "4f4b92e1fa983dd55423c9379315b26da1cb5fe44e3b5b04b32365dc8cd65ba7"),
        // The App Clip's chip reader, based on NFCPassportReader (MIT, see its LICENSE)
        .target(
            name: "ZKPassportChipReader",
            dependencies: ["ZKPassportOpenSSL"],
            exclude: ["LICENSE"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "ZKPassportChipReaderTests", dependencies: ["ZKPassportChipReader", "ZKPassportOpenSSL"]),
        .target(
            name: "ZKPassport",
            dependencies: [
                "ZKPassportMobile",
                "ZKPassportChipReader",
                .product(name: "Swoir", package: "Swoir"),
                .product(name: "Swoirenberg", package: "Swoirenberg"),
            ],
            // The Rust core reads the size of the files it keeps in the app's cache folder
            resources: [.copy("PrivacyInfo.xcprivacy")]
        ),
        .target(
            name: "ZKPassportCameraRead",
            dependencies: [
                "ZKPassport",
                .product(name: "DocumentReader", package: "DocumentReader-Swift-Package"),
                .product(name: "FullAuth", package: "DocumentReaderFullAuth-Swift-Package"),
            ]
        ),
    ]
)
