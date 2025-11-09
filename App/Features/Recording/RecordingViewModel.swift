import Combine
import Foundation
@preconcurrency import AudioEngineKit

// Coreモジュールから型をインポート（実際のXcodeプロジェクトでは適切なモジュール名を使用）
// ここでは同じターゲット内にあると仮定

/// 録音画面のViewModel
@MainActor
public final class RecordingViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published public private(set) var isRecording = false
    @Published public private(set) var isPaused = false
    @Published public private(set) var recordingDuration: TimeInterval = 0.0
    @Published public private(set) var inputLevel: Float = 0.0
    @Published public private(set) var errorMessage: String?
    @Published public private(set) var savedRecordingMetadata: RecordingMetadata?
    
    // MARK: - Private Properties
    
    private let recordingEngine: RecordingEngineProtocol
    private let sessionCoordinator: AudioSessionCoordinator
    private let repository: RecordingRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var recordingURL: URL?
    
    // MARK: - Initialization
    
    public init(
        recordingEngine: RecordingEngineProtocol,
        sessionCoordinator: AudioSessionCoordinator,
        repository: RecordingRepositoryProtocol
    ) {
        self.recordingEngine = recordingEngine
        self.sessionCoordinator = sessionCoordinator
        self.repository = repository
        
        setupBindings()
    }
    
    // MARK: - Public Methods
    
    /// 録音を開始
    public func startRecording() {
        do {
            // 一時ファイルのURLを生成
            let tempDirectory = FileManager.default.temporaryDirectory
            let fileName = "recording_\(UUID().uuidString).m4a"
            let url = tempDirectory.appendingPathComponent(fileName)
            
            try recordingEngine.startRecording(to: url)
            recordingURL = url
            isRecording = true
            isPaused = false
            errorMessage = nil
            savedRecordingMetadata = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    /// 録音を停止
    public func stopRecording() async {
        do {
            let url = try await recordingEngine.stopRecording()
            recordingURL = url
            
            // リポジトリに保存
            let metadata = try await repository.saveRecording(from: url)
            savedRecordingMetadata = metadata
            
            isRecording = false
            isPaused = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    /// 録音を一時停止
    public func pauseRecording() {
        do {
            try recordingEngine.pauseRecording()
            isPaused = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    /// 録音を再開
    public func resumeRecording() {
        do {
            try recordingEngine.resumeRecording()
            isPaused = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - Private Methods
    
    private func setupBindings() {
        // 録音状態の監視
        recordingEngine.recordingState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                switch state {
                case .idle, .stopped:
                    self.isRecording = false
                    self.isPaused = false
                case .recording:
                    self.isRecording = true
                    self.isPaused = false
                case .paused:
                    self.isPaused = true
                case .error(let error):
                    self.errorMessage = error.localizedDescription
                    self.isRecording = false
                }
            }
            .store(in: &cancellables)
        
        // 録音時間の監視
        Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.recordingDuration = self.recordingEngine.currentDuration
            }
            .store(in: &cancellables)
        
        // 入力レベルの監視
        recordingEngine.inputLevel
            .receive(on: DispatchQueue.main)
            .assign(to: &$inputLevel)
    }
}

