import ProjectDescription

// MARK: - Constants

let organizationName = "com.newrec"
let bundleIdPrefix = "\(organizationName)"
let deploymentTarget: DeploymentTargets = .iOS("18.5")

// MARK: - Project

let project = Project(
    name: "NewRec",
    organizationName: organizationName,
    packages: [
        // ローカルのAudioEngineKitパッケージ
        .package(path: "Packages/AudioEngineKit")
    ],
    settings: .settings(
        base: [
            "SWIFT_VERSION": "6.0"
        ]
    ),
    targets: [
        // MARK: - App Target
        .target(
            name: "NewRec",
            destinations: .iOS,
            product: .app,
            bundleId: "\(bundleIdPrefix).app",
            deploymentTargets: deploymentTarget,
            infoPlist: .extendingDefault(
                with: [
                    "NSMicrophoneUsageDescription": "このアプリは録音機能を使用するためにマイクへのアクセスが必要です。",
                    "UILaunchScreen": [
                        "UIColorName": "",
                        "UIImageName": ""
                    ]
                ]
            ),
            sources: [
                "App/**",
                "Core/**"
            ],
            resources: [
                "App/Resources/**"
            ],
            dependencies: [
                .package(product: "AudioEngineKit")
            ],
            settings: .settings(
                base: [
                    "SWIFT_VERSION": "6.0",
                    "SWIFT_STRICT_CONCURRENCY": "complete"
                ],
                configurations: [
                    .debug(name: .debug),
                    .release(name: .release)
                ]
            )
        ),
        
        // MARK: - Core AudioEngine Target
        .target(
            name: "CoreAudioEngine",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleIdPrefix).Core.AudioEngine",
            deploymentTargets: deploymentTarget,
            sources: [
                "Core/AudioEngine/**"
            ],
            dependencies: [
                .package(product: "AudioEngineKit")
            ],
            settings: .settings(
                base: [
                    "SWIFT_VERSION": "6.0",
                    "SWIFT_STRICT_CONCURRENCY": "complete"
                ]
            )
        ),
        
        // MARK: - Core DataAccess Target
        .target(
            name: "CoreDataAccess",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleIdPrefix).Core.DataAccess",
            deploymentTargets: deploymentTarget,
            sources: [
                "Core/DataAccess/**"
            ],
            settings: .settings(
                base: [
                    "SWIFT_VERSION": "6.0",
                    "SWIFT_STRICT_CONCURRENCY": "complete"
                ]
            )
        ),
        
        // MARK: - Tests
        .target(
            name: "NewRecTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleIdPrefix).app.tests",
            deploymentTargets: deploymentTarget,
            sources: [
                "Tests/Unit/**"
            ],
            dependencies: [
                .target(name: "NewRec"),
                .target(name: "CoreAudioEngine"),
                .target(name: "CoreDataAccess"),
                .package(product: "AudioEngineKit")
            ],
            settings: .settings(
                base: [
                    "SWIFT_VERSION": "6.0"
                ]
            )
        ),
        
        .target(
            name: "NewRecUITests",
            destinations: .iOS,
            product: .uiTests,
            bundleId: "\(bundleIdPrefix).app.uitests",
            deploymentTargets: deploymentTarget,
            sources: [
                "Tests/UI/**"
            ],
            dependencies: [
                .target(name: "NewRec")
            ],
            settings: .settings(
                base: [
                    "SWIFT_VERSION": "6.0"
                ]
            )
        )
    ],
    schemes: [
        .scheme(
            name: "NewRec",
            shared: true,
            buildAction: .buildAction(targets: ["NewRec"]),
            testAction: .targets(
                ["NewRecTests", "NewRecUITests"],
                configuration: .debug,
                options: .options(
                    coverage: true,
                    codeCoverageTargets: ["NewRec"]
                )
            ),
            runAction: .runAction(configuration: .debug)
        )
    ]
)

