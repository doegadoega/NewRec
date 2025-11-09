import AVFoundation
import Combine
import Foundation
import AudioEngineKit

/// 再生エンジンのプロトコル
@MainActor
public protocol PlaybackEngineProtocol {
    /// 再生状態のストリーム
    var playbackState: AnyPublisher<PlaybackState, Never> { get }
    
    /// 現在の再生位置（秒）のストリーム
    var currentTime: AnyPublisher<TimeInterval, Never> { get }
    
    /// 現在の再生位置（秒）
    var currentPosition: TimeInterval { get }
    
    /// 総再生時間（秒）
    var duration: TimeInterval { get }
    
    /// 再生を開始
    /// - Parameter url: 再生するファイルのURL
    func play(url: URL) throws
    
    /// 再生を停止
    func stop()
    
    /// 再生を一時停止
    func pause()
    
    /// 再生を再開
    func resume()
    
    /// 指定位置にシーク
    /// - Parameter time: シーク先の時間（秒）
    func seek(to time: TimeInterval)
}

/// 再生状態
public enum PlaybackState {
    case idle
    case playing
    case paused
    case stopped
    case error(Error)
}

/// AVPlayerベースの再生エンジン実装
@MainActor
public final class PlaybackEngine: NSObject, PlaybackEngineProtocol, ObservableObject {
    
    // MARK: - Published Properties
    
    @Published private(set) var state: PlaybackState = .idle
    @Published private(set) var position: TimeInterval = 0.0
    
    public var playbackState: AnyPublisher<PlaybackState, Never> {
        $state.eraseToAnyPublisher()
    }
    
    public var currentTime: AnyPublisher<TimeInterval, Never> {
        $position.eraseToAnyPublisher()
    }
    
    // MARK: - Public Properties
    
    public private(set) var currentPosition: TimeInterval = 0.0
    public private(set) var duration: TimeInterval = 0.0
    
    // MARK: - Private Properties
    
    private var player: AVPlayer?
    private var timeObserver: Any?
    private let sessionCoordinator: AudioSessionCoordinator
    
    // MARK: - Initialization
    
    public init(sessionCoordinator: AudioSessionCoordinator) {
        self.sessionCoordinator = sessionCoordinator
        super.init()
    }
    
    // MARK: - Public Methods
    
    public func play(url: URL) throws {
        // 既存のプレイヤーをクリーンアップ
        cleanup()
        
        // セッションをアクティブ化
        try sessionCoordinator.activateForPlayback()
        
        // プレイヤーを作成
        let playerItem = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: playerItem)
        self.player = newPlayer
        
        // 時間監視を設定
        setupTimeObserver()
        
        // 通知を設定
        setupNotifications(for: playerItem)
        
        // 再生開始
        newPlayer.play()
        state = .playing
        
        // 総時間を取得
        Task {
            await updateDuration()
        }
    }
    
    public func stop() {
        player?.pause()
        player?.seek(to: .zero)
        cleanup()
        state = .stopped
        position = 0.0
        currentPosition = 0.0
        
        // セッションを非アクティブ化
        try? sessionCoordinator.deactivate()
    }
    
    public func pause() {
        player?.pause()
        state = .paused
    }
    
    public func resume() {
        player?.play()
        state = .playing
    }
    
    public func seek(to time: TimeInterval) {
        let cmTime = CMTime(seconds: time, preferredTimescale: 600)
        player?.seek(to: cmTime)
        position = time
        currentPosition = time
    }
    
    // MARK: - Private Methods
    
    private func cleanup() {
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
            timeObserver = nil
        }
        player = nil
    }
    
    private func setupTimeObserver() {
        let interval = CMTime(seconds: 0.1, preferredTimescale: 600)
        timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self else { return }
            let seconds = CMTimeGetSeconds(time)
            self.position = seconds
            self.currentPosition = seconds
        }
    }
    
    private func setupNotifications(for item: AVPlayerItem) {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(playerItemDidFinishPlaying),
            name: .AVPlayerItemDidPlayToEndTime,
            object: item
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(playerItemFailedToPlay),
            name: .AVPlayerItemFailedToPlayToEndTime,
            object: item
        )
    }
    
    private func updateDuration() async {
        guard let player = player else { return }
        do {
            let duration = try await player.currentItem?.asset.load(.duration)
            if let duration = duration {
                self.duration = CMTimeGetSeconds(duration)
            }
        } catch {
            // エラーは無視（durationが取得できない場合）
            print("Failed to load duration: \(error)")
        }
    }
    
    @objc private func playerItemDidFinishPlaying() {
        stop()
    }
    
    @objc private func playerItemFailedToPlay(_ notification: Notification) {
        if let error = notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error {
            state = .error(error)
        } else {
            state = .error(PlaybackError.unknown)
        }
    }
}

// MARK: - PlaybackError

public enum PlaybackError: LocalizedError {
    case invalidURL
    case failedToLoad
    case unknown
    
    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "無効なURLです"
        case .failedToLoad:
            return "ファイルの読み込みに失敗しました"
        case .unknown:
            return "不明なエラーが発生しました"
        }
    }
}

