import ProjectDescription

/// 共通の設定を定義するヘルパー
public enum ProjectSettings {
    public static let baseSettings: SettingsDictionary = [
        "SWIFT_VERSION": "6.0",
        "SWIFT_STRICT_CONCURRENCY": "complete",
        "IPHONEOS_DEPLOYMENT_TARGET": "18.5",
        "SWIFT_ACTIVE_COMPILATION_CONDITIONS": "$(inherited)",
        "GCC_PREPROCESSOR_DEFINITIONS": "$(inherited)"
    ]
    
    public static let debugSettings: SettingsDictionary = [
        "SWIFT_OPTIMIZATION_LEVEL": "-Onone",
        "SWIFT_ACTIVE_COMPILATION_CONDITIONS": "DEBUG $(inherited)"
    ]
    
    public static let releaseSettings: SettingsDictionary = [
        "SWIFT_OPTIMIZATION_LEVEL": "-O",
        "SWIFT_COMPILATION_MODE": "wholemodule"
    ]
}

/// 共通の依存関係
public enum Dependencies {
    public static let audioEngineKit: TargetDependency = .package(product: "AudioEngineKit")
}

/// 共通の設定
public enum Config {
    public static let organizationName = "com.newrec"
    public static let bundleIdPrefix = "\(organizationName)"
    public static let deploymentTarget: DeploymentTargets = .iOS("18.5")
}

