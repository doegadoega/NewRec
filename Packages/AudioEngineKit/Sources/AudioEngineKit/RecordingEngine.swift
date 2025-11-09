import AVFoundation
import Combine
import Foundation

/// 録音エンジンのプロトコル
@MainActor
public protocol RecordingEngineProtocol: Sendable {
    /// 録音状態のストリーム
    var recordingState: AnyPublisher<RecordingState, Never> { get }
    
    /// 入力レベル（0.0〜1.0）のストリーム
    var inputLevel: AnyPublisher<Float, Never> { get }
    
    /// 現在の録音時間（秒）
    var currentDuration: TimeInterval { get }
    
    /// 録音を開始
    /// - Parameter url: 保存先のURL
    /// - Throws: 録音開始エラー
    func startRecording(to url: URL) throws
    
    /// 録音を停止
    /// - Returns: 録音されたファイルのURL
    func stopRecording() async throws -> URL
    
    /// 録音を一時停止
    func pauseRecording() throws
    
    /// 録音を再開
    func resumeRecording() throws
}

/// 録音状態
public enum RecordingState: Equatable {
    case idle
    case recording
    case paused
    case stopped
    case error(Error)
    
    public static func == (lhs: RecordingState, rhs: RecordingState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.recording, .recording), (.paused, .paused), (.stopped, .stopped):
            return true
        case (.error(let lhsError), .error(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription
        default:
            return false
        }
    }
}

/// AVAudioRecorderベースの録音エンジン実装
@MainActor
public final class RecordingEngine: NSObject, RecordingEngineProtocol {
    
    // MARK: - Published Properties
    
    @Published private(set) var state: RecordingState = .idle
    @Published private(set) var level: Float = 0.0
    
    public var recordingState: AnyPublisher<RecordingState, Never> {
        $state.eraseToAnyPublisher()
    }
    
    public var inputLevel: AnyPublisher<Float, Never> {
        $level.eraseToAnyPublisher()
    }
    
    // MARK: - Public Properties
    
    public private(set) var currentDuration: TimeInterval = 0.0
    
    // MARK: - Private Properties
    
    private var audioRecorder: AVAudioRecorder?
    private var levelTimer: Timer?
    private var durationTimer: Timer?
    private var outputURL: URL?
    private let sessionCoordinator: AudioSessionCoordinator
    
    // MARK: - Initialization
    
    public init(sessionCoordinator: AudioSessionCoordinator) {
        self.sessionCoordinator = sessionCoordinator
        super.init()
    }
    
    // MARK: - Public Methods
    
    public func startRecording(to url: URL) throws {
        guard state == .idle || state == .stopped else {
            throw RecordingError.invalidState
        }
        
        // セッションをアクティブ化
        try sessionCoordinator.activateForRecording()
        
        // 録音設定
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100.0,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        // 録音器を作成
        let recorder = try AVAudioRecorder(url: url, settings: settings)
        recorder.delegate = self
        recorder.isMeteringEnabled = true
        recorder.prepareToRecord()
        
        self.audioRecorder = recorder
        self.outputURL = url
        
        // 録音開始
        guard recorder.record() else {
            throw RecordingError.failedToStart
        }
        
        state = .recording
        startMonitoring()
    }
    
    public func stopRecording() async throws -> URL {
        guard let recorder = audioRecorder,
              let url = outputURL else {
            throw RecordingError.notRecording
        }
        
        recorder.stop()
        stopMonitoring()
        
        // セッションを非アクティブ化
        try? sessionCoordinator.deactivate()
        
        state = .stopped
        currentDuration = 0.0
        
        return url
    }
    
    public func pauseRecording() throws {
        guard let recorder = audioRecorder,
              state == .recording else {
            throw RecordingError.invalidState
        }
        
        recorder.pause()
        stopMonitoring()
        state = .paused
    }
    
    public func resumeRecording() throws {
        guard let recorder = audioRecorder,
              state == .paused else {
            throw RecordingError.invalidState
        }
        
        guard recorder.record() else {
            throw RecordingError.failedToResume
        }
        
        startMonitoring()
        state = .recording
    }
    
    // MARK: - Private Methods
    
    private func startMonitoring() {
        // レベル監視
        levelTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateInputLevel()
            }
        }
        
        // 時間監視
        durationTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateDuration()
            }
        }
    }
    
    private func stopMonitoring() {
        levelTimer?.invalidate()
        levelTimer = nil
        durationTimer?.invalidate()
        durationTimer = nil
    }
    
    private func updateInputLevel() {
        guard let recorder = audioRecorder else { return }
        recorder.updateMeters()
        let averagePower = recorder.averagePower(forChannel: 0)
        // -160dBから0dBを0.0から1.0に変換
        let normalizedLevel = pow(10, averagePower / 20)
        level = min(max(normalizedLevel, 0.0), 1.0)
    }
    
    private func updateDuration() {
        guard let recorder = audioRecorder else { return }
        currentDuration = recorder.currentTime
    }
}

// MARK: - AVAudioRecorderDelegate

extension RecordingEngine: AVAudioRecorderDelegate {
    public nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        Task { @MainActor in
            if !flag {
                state = .error(RecordingError.recordingFailed)
            }
        }
    }
    
    public nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        Task { @MainActor in
            state = .error(error ?? RecordingError.unknown)
        }
    }
}

// MARK: - RecordingError

public enum RecordingError: LocalizedError {
    case invalidState
    case notRecording
    case failedToStart
    case failedToResume
    case recordingFailed
    case unknown
    
    public var errorDescription: String? {
        switch self {
        case .invalidState:
            return "録音状態が無効です"
        case .notRecording:
            return "録音中ではありません"
        case .failedToStart:
            return "録音の開始に失敗しました"
        case .failedToResume:
            return "録音の再開に失敗しました"
        case .recordingFailed:
            return "録音が失敗しました"
        case .unknown:
            return "不明なエラーが発生しました"
        }
    }
}

