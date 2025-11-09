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
    @Published public private(set) var backupStatus: BackupStatus = .idle
    
    // MARK: - Private Properties
    
    private let recordingEngine: RecordingEngineProtocol
    private let sessionCoordinator: AudioSessionCoordinator
    private let repository: RecordingRepositoryProtocol
    private var backupCoordinator: RecordingBackupCoordinator?
    private var cancellables = Set<AnyCancellable>()
    private var recordingURL: URL?
    private var errorMessageTimer: Timer?
    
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
        setupBackupCoordinator()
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
            
            // バックアップを開始
            backupCoordinator?.startBackup(for: url)
            backupStatus = .backingUp
        } catch {
            setErrorMessage(error.localizedDescription)
        }
    }
    
    /// 録音を停止
    public func stopRecording() async {
        do {
            // バックアップを停止
            backupCoordinator?.stopBackup()
            
            let url = try await recordingEngine.stopRecording()
            recordingURL = url
            
            // リポジトリに保存
            let metadata = try await repository.saveRecording(from: url)
            savedRecordingMetadata = metadata
            
            isRecording = false
            isPaused = false
            backupStatus = .completed
            
            // バックアップをクリア（正常に保存されたため）
            try? backupCoordinator?.clearAllBackups()
        } catch {
            setErrorMessage(error.localizedDescription)
            backupStatus = .error(error)
        }
    }
    
    /// 録音を一時停止
    public func pauseRecording() {
        do {
            try recordingEngine.pauseRecording()
            isPaused = true
            backupCoordinator?.stopBackup()
            backupStatus = .paused
        } catch {
            setErrorMessage(error.localizedDescription)
        }
    }
    
    /// 録音を再開
    public func resumeRecording() {
        do {
            try recordingEngine.resumeRecording()
            isPaused = false
            
            // バックアップを再開
            if let url = recordingURL {
                backupCoordinator?.startBackup(for: url)
                backupStatus = .backingUp
            }
        } catch {
            setErrorMessage(error.localizedDescription)
        }
    }
    
    /// クラッシュ復旧を試みる
    /// - Returns: 復旧可能な録音ファイルのURL（存在しない場合はnil）
    public func attemptRecovery() -> URL? {
        return backupCoordinator?.attemptRecovery()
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
                    self.setErrorMessage(error.localizedDescription)
                    self.isRecording = false
                    self.backupStatus = .error(error)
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
        
        // エラーメッセージの監視（自動クリア）
        $errorMessage
            .sink { [weak self] message in
                guard let self = self else { return }
                // 既存のタイマーをキャンセル
                self.errorMessageTimer?.invalidate()
                self.errorMessageTimer = nil
                
                // エラーメッセージが設定されたら、3秒後に自動的にクリア
                if message != nil {
                    let timer = Timer(timeInterval: 3.0, repeats: false) { [weak self] _ in
                        Task { @MainActor in
                            self?.errorMessage = nil
                        }
                    }
                    RunLoop.main.add(timer, forMode: .common)
                    self.errorMessageTimer = timer
                }
            }
            .store(in: &cancellables)
    }
    
    /// エラーメッセージを設定（自動クリアのタイマーも管理）
    private func setErrorMessage(_ message: String?) {
        errorMessage = message
        // タイマーはsetupBindingsの$errorMessage監視で自動的に設定される
    }
    
    private func setupBackupCoordinator() {
        do {
            backupCoordinator = try RecordingBackupCoordinator()
            
            // バックアップ状態の監視
            backupCoordinator?.$lastBackupTime
                .sink { [weak self] _ in
                    guard let self = self else { return }
                    if self.backupCoordinator?.backupCount ?? 0 > 0 {
                        self.backupStatus = .backingUp
                    }
                }
                .store(in: &cancellables)
        } catch {
            print("Failed to setup backup coordinator: \(error)")
        }
    }
}

// MARK: - BackupStatus

public enum BackupStatus {
    case idle
    case backingUp
    case paused
    case completed
    case error(Error)
}


