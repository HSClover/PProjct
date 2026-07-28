import PackageDescription
import AppleProductTypes

let package = Package(
    name: "PProjct",
    platforms: [
        .iOS("26.0")
    ],
    products: [
        .iOSApplication(
            name: "PProjct",
            targets: ["AppModule"],
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .openBook),
            accentColor: .presetColor(.pink),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ],
            capabilities: [
                .photoLibrary(purposeString: "필기 문서를 선택하여 작업할 수 있습니다."),
                .camera(purposeString: "문서를 촬영하여 실시간으로 작업할 수 있습니다.")
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: ".",
            swiftSettings: [
                .enableUpcomingFeature("BareSlashRegexLiterals")
            ]
        )
    ]
)
