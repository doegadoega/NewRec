import AVFoundation
import Combine
import Foundation

/// AVAudioSessionのライフサイクルと割り込み管理を担当するコーディネーター
/// iOS 18.5以降の追加APIにも対応
@MainActor
public final class AudioSessionCoordinator {
    
    // MARK: - Published Properties
    
    /// 現在のオーディオセッションの状態
    @Published public private(set) var sessionState: SessionState = .inactive
    
    /// 現在のオーディオルート情報
    @Published public private(set) var currentRoute: AudioRoute = .builtInSpeaker
    
    /// 割り込みイベントのストリーム
    public let interruptionEvents = PassthroughSubject<InterruptionEvent, Never>()
    
    /// ルート変更イベントのストリーム
    public let routeChangeEvents = PassthroughSubject<RouteChangeEvent, Never>()
    
    // MARK: - Private Properties
    
    private let audioSession: AVAudioSession
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    public init(audioSession: AVAudioSession = .sharedInstance()) {
        self.audioSession = audioSession
        setupNotifications()
    }
    
    // MARK: - Public Methods
    
    /// 録音用のセッションをアクティブ化
    /// - Throws: AVAudioSessionの設定エラー
    public func activateForRecording() throws {
        try audioSession.setCategory(.record, mode: .default, options: [])
        try audioSession.setActive(true)
        sessionState = .recording
    }
    
    /// 再生用のセッションをアクティブ化
    /// - Throws: AVAudioSessionの設定エラー
    public func activateForPlayback() throws {
        try audioSession.setCategory(.playback, mode: .default, options: [])
        try audioSession.setActive(true)
        sessionState = .playback
    }
    
    /// 録音と再生の両方に対応したセッションをアクティブ化
    /// - Throws: AVAudioSessionの設定エラー
    public func activateForPlayAndRecord() throws {
        try audioSession.setCategory(
            .playAndRecord,
            mode: .default,
            options: [.defaultToSpeaker, .allowBluetooth]
        )
        try audioSession.setActive(true)
        sessionState = .playAndRecord
    }
    
    /// セッションを非アクティブ化
    /// - Throws: AVAudioSessionの設定エラー
    public func deactivate() throws {
        try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        sessionState = .inactive
    }
    
    /// 現在のオーディオルートを更新
    public func updateCurrentRoute() {
        let route = audioSession.currentRoute
        if let output = route.outputs.first {
            currentRoute = AudioRoute(from: output.portType)
        } else {
            currentRoute = .builtInSpeaker
        }
    }
    
    // MARK: - Private Methods
    
    private func setupNotifications() {
        // 割り込み通知の監視
        NotificationCenter.default.publisher(
            for: AVAudioSession.interruptionNotification
        )
        .sink { [weak self] notification in
            self?.handleInterruption(notification)
        }
        .store(in: &cancellables)
        
        // ルート変更通知の監視
        NotificationCenter.default.publisher(
            for: AVAudioSession.routeChangeNotification
        )
        .sink { [weak self] notification in
            self?.handleRouteChange(notification)
        }
        .store(in: &cancellables)
    }
    
    private func handleInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }
        
        switch type {
        case .began:
            interruptionEvents.send(.began)
            sessionState = .interrupted
        case .ended:
            if let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt {
                let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
                interruptionEvents.send(.ended(shouldResume: options.contains(.shouldResume)))
            } else {
                interruptionEvents.send(.ended(shouldResume: false))
            }
        @unknown default:
            break
        }
    }
    
    private func handleRouteChange(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else {
            return
        }
        
        updateCurrentRoute()
        routeChangeEvents.send(RouteChangeEvent(reason: reason, newRoute: currentRoute))
    }
}

// MARK: - Supporting Types

public enum SessionState {
    case inactive
    case recording
    case playback
    case playAndRecord
    case interrupted
}

public enum AudioRoute {
    case builtInSpeaker
    case builtInReceiver
    case headphones
    case bluetooth
    case airPlay
    case usb
    case hdmi
    case unknown
    
    init(from portType: AVAudioSession.Port) {
        switch portType {
        case .builtInSpeaker:
            self = .builtInSpeaker
        case .builtInReceiver:
            self = .builtInReceiver
        case .headphones:
            self = .headphones
        case .bluetoothA2DP, .bluetoothLE, .bluetoothHFP:
            self = .bluetooth
        case .airPlay:
            self = .airPlay
        case .usbAudio:
            self = .usb
        case .hdmi:
            self = .hdmi
        default:
            self = .unknown
        }
    }
}

public enum InterruptionEvent {
    case began
    case ended(shouldResume: Bool)
}

public struct RouteChangeEvent {
    public let reason: AVAudioSession.RouteChangeReason
    public let newRoute: AudioRoute
}

