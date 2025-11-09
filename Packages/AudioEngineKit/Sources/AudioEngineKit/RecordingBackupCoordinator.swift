import Foundation
import Combine

/// 録音バックアップコーディネーター
/// 録音中の一時ファイルを定期的にバックアップし、クラッシュ復旧を可能にする
@MainActor
public final class RecordingBackupCoordinator {
    
    // MARK: - Published Properties
    
    @Published public private(set) var lastBackupTime: Date?
    @Published public private(set) var backupCount: Int = 0
    
    // MARK: - Constants
    
    /// バックアップ間隔（秒）
    public let backupInterval: TimeInterval
    
    /// バックアップ保存先ディレクトリ
    public let backupDirectory: URL
    
    // MARK: - Private Properties
    
    private var backupTimer: Timer?
    private var currentRecordingURL: URL?
    private let fileManager = FileManager.default
    
    // MARK: - Initialization
    
    /// バックアップコーディネーターを初期化
    /// - Parameters:
    ///   - backupInterval: バックアップ間隔（デフォルト: 30秒）
    ///   - backupDirectory: バックアップ保存先（デフォルト: Documents/Backups）
    public init(
        backupInterval: TimeInterval = 30.0,
        backupDirectory: URL? = nil
    ) throws {
        self.backupInterval = backupInterval
        
        let documentsURL = fileManager.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first!
        
        self.backupDirectory = backupDirectory ?? documentsURL.appendingPathComponent("Backups")
        
        // バックアップディレクトリを作成
        try fileManager.createDirectory(
            at: self.backupDirectory,
            withIntermediateDirectories: true
        )
    }
    
    // MARK: - Public Methods
    
    /// 録音のバックアップを開始
    /// - Parameter recordingURL: 録音中のファイルのURL
    public func startBackup(for recordingURL: URL) {
        stopBackup()
        
        currentRecordingURL = recordingURL
        
        // 即座に最初のバックアップを実行
        performBackup()
        
        // 定期的なバックアップを開始
        backupTimer = Timer.scheduledTimer(
            withTimeInterval: backupInterval,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in
                self?.performBackup()
            }
        }
    }
    
    /// バックアップを停止
    public func stopBackup() {
        backupTimer?.invalidate()
        backupTimer = nil
        currentRecordingURL = nil
    }
    
    /// 手動でバックアップを実行
    public func performBackup() {
        guard let recordingURL = currentRecordingURL,
              fileManager.fileExists(atPath: recordingURL.path) else {
            return
        }
        
        do {
            let timestamp = Date().timeIntervalSince1970
            let backupFileName = "backup_\(timestamp).m4a"
            let backupURL = backupDirectory.appendingPathComponent(backupFileName)
            
            // ファイルをコピー
            if fileManager.fileExists(atPath: backupURL.path) {
                try fileManager.removeItem(at: backupURL)
            }
            try fileManager.copyItem(at: recordingURL, to: backupURL)
            
            lastBackupTime = Date()
            backupCount += 1
            
            // 古いバックアップを削除（最新の5つを保持）
            cleanupOldBackups(keeping: 5)
            
        } catch {
            print("Backup failed: \(error)")
        }
    }
    
    /// 最新のバックアップを取得
    /// - Returns: 最新のバックアップファイルのURL（存在しない場合はnil）
    public func getLatestBackup() -> URL? {
        guard let backups = try? fileManager.contentsOfDirectory(
            at: backupDirectory,
            includingPropertiesForKeys: [.creationDateKey],
            options: []
        ) else {
            return nil
        }
        
        let sortedBackups = backups.sorted { url1, url2 in
            let date1 = (try? url1.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? Date.distantPast
            let date2 = (try? url2.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? Date.distantPast
            return date1 > date2
        }
        
        return sortedBackups.first
    }
    
    /// すべてのバックアップを削除
    public func clearAllBackups() throws {
        let backups = try fileManager.contentsOfDirectory(
            at: backupDirectory,
            includingPropertiesForKeys: [],
            options: []
        )
        
        for backup in backups {
            try fileManager.removeItem(at: backup)
        }
        
        backupCount = 0
        lastBackupTime = nil
    }
    
    /// クラッシュ復旧を試みる
    /// - Returns: 復旧可能な録音ファイルのURL（存在しない場合はnil）
    public func attemptRecovery() -> URL? {
        guard let latestBackup = getLatestBackup(),
              fileManager.fileExists(atPath: latestBackup.path) else {
            return nil
        }
        
        // バックアップファイルのサイズを確認（0バイトの場合は無効）
        if let attributes = try? fileManager.attributesOfItem(atPath: latestBackup.path),
           let fileSize = attributes[.size] as? Int64,
           fileSize > 0 {
            return latestBackup
        }
        
        return nil
    }
    
    // MARK: - Private Methods
    
    private func cleanupOldBackups(keeping count: Int) {
        guard let backups = try? fileManager.contentsOfDirectory(
            at: backupDirectory,
            includingPropertiesForKeys: [.creationDateKey],
            options: []
        ) else {
            return
        }
        
        let sortedBackups = backups.sorted { url1, url2 in
            let date1 = (try? url1.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? Date.distantPast
            let date2 = (try? url2.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? Date.distantPast
            return date1 > date2
        }
        
        // 古いバックアップを削除
        if sortedBackups.count > count {
            for backup in sortedBackups.dropFirst(count) {
                try? fileManager.removeItem(at: backup)
            }
        }
    }
}

