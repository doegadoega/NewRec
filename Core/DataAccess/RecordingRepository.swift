import Foundation
import Combine

/// 録音ファイルのリポジトリプロトコル
public protocol RecordingRepositoryProtocol {
    /// すべての録音ファイルを取得
    func getAllRecordings() async throws -> [RecordingMetadata]
    
    /// 録音ファイルを保存
    /// - Parameter url: 保存するファイルのURL
    /// - Returns: 保存されたメタデータ
    func saveRecording(from url: URL) async throws -> RecordingMetadata
    
    /// 録音ファイルを削除
    /// - Parameter id: 録音ID
    func deleteRecording(id: UUID) async throws
    
    /// 録音ファイルのURLを取得
    /// - Parameter id: 録音ID
    /// - Returns: ファイルのURL
    func getRecordingURL(id: UUID) -> URL?
    
    /// 録音ファイルの総数を取得
    func getRecordingCount() async throws -> Int
    
    /// 録音時間の合計（秒）を取得
    func getTotalDuration() async throws -> TimeInterval
}

/// 録音メタデータ
public struct RecordingMetadata: Identifiable, Codable {
    public let id: UUID
    public let fileName: String
    public let createdAt: Date
    public let duration: TimeInterval
    public let fileSize: Int64
    
    public init(
        id: UUID = UUID(),
        fileName: String,
        createdAt: Date = Date(),
        duration: TimeInterval,
        fileSize: Int64
    ) {
        self.id = id
        self.fileName = fileName
        self.createdAt = createdAt
        self.duration = duration
        self.fileSize = fileSize
    }
}

/// ローカルファイルシステムベースの録音リポジトリ実装
public final class RecordingRepository: RecordingRepositoryProtocol {
    
    // MARK: - Constants
    
    private let maxRecordings = 50
    private let maxTotalDuration: TimeInterval = 600 // 10分 = 600秒
    
    // MARK: - Properties
    
    private let recordingsDirectory: URL
    private let metadataFileURL: URL
    
    // MARK: - Initialization
    
    public init(recordingsDirectory: URL? = nil) throws {
        let documentsURL = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first!
        
        self.recordingsDirectory = recordingsDirectory ?? documentsURL.appendingPathComponent("Recordings")
        self.metadataFileURL = self.recordingsDirectory.appendingPathComponent("metadata.json")
        
        // ディレクトリを作成
        try FileManager.default.createDirectory(
            at: self.recordingsDirectory,
            withIntermediateDirectories: true
        )
    }
    
    // MARK: - Public Methods
    
    public func getAllRecordings() async throws -> [RecordingMetadata] {
        guard FileManager.default.fileExists(atPath: metadataFileURL.path) else {
            return []
        }
        
        let data = try Data(contentsOf: metadataFileURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([RecordingMetadata].self, from: data)
    }
    
    public func saveRecording(from url: URL) async throws -> RecordingMetadata {
        // 制限チェック
        let currentCount = try await getRecordingCount()
        guard currentCount < maxRecordings else {
            throw RepositoryError.maxRecordingsReached
        }
        
        let currentDuration = try await getTotalDuration()
        let fileAttributes = try FileManager.default.attributesOfItem(atPath: url.path)
        let fileSize = fileAttributes[.size] as? Int64 ?? 0
        
        // 簡易的な時間取得（実際にはAVAssetを使用することを推奨）
        let duration: TimeInterval = 0.0 // TODO: 実際のファイルから取得
        
        guard currentDuration + duration <= maxTotalDuration else {
            throw RepositoryError.maxDurationReached
        }
        
        // ファイルを保存先にコピー
        let fileName = "\(UUID().uuidString).m4a"
        let destinationURL = recordingsDirectory.appendingPathComponent(fileName)
        try FileManager.default.copyItem(at: url, to: destinationURL)
        
        // メタデータを作成
        let metadata = RecordingMetadata(
            fileName: fileName,
            duration: duration,
            fileSize: fileSize
        )
        
        // メタデータを保存
        var allRecordings = try await getAllRecordings()
        allRecordings.append(metadata)
        try await saveMetadata(allRecordings)
        
        return metadata
    }
    
    public func deleteRecording(id: UUID) async throws {
        var allRecordings = try await getAllRecordings()
        guard let index = allRecordings.firstIndex(where: { $0.id == id }) else {
            throw RepositoryError.recordingNotFound
        }
        
        let metadata = allRecordings[index]
        
        // ファイルを削除
        let fileURL = recordingsDirectory.appendingPathComponent(metadata.fileName)
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try FileManager.default.removeItem(at: fileURL)
        }
        
        // メタデータから削除
        allRecordings.remove(at: index)
        try await saveMetadata(allRecordings)
    }
    
    public func getRecordingURL(id: UUID) -> URL? {
        // メタデータを同期的に読み込む（簡易実装）
        guard let data = try? Data(contentsOf: metadataFileURL),
              let metadata = try? JSONDecoder().decode([RecordingMetadata].self, from: data),
              let recording = metadata.first(where: { $0.id == id }) else {
            return nil
        }
        
        return recordingsDirectory.appendingPathComponent(recording.fileName)
    }
    
    public func getRecordingCount() async throws -> Int {
        let recordings = try await getAllRecordings()
        return recordings.count
    }
    
    public func getTotalDuration() async throws -> TimeInterval {
        let recordings = try await getAllRecordings()
        return recordings.reduce(0) { $0 + $1.duration }
    }
    
    // MARK: - Private Methods
    
    private func saveMetadata(_ metadata: [RecordingMetadata]) async throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        let data = try encoder.encode(metadata)
        try data.write(to: metadataFileURL)
    }
}

// MARK: - RepositoryError

public enum RepositoryError: LocalizedError {
    case maxRecordingsReached
    case maxDurationReached
    case recordingNotFound
    case fileNotFound
    
    public var errorDescription: String? {
        switch self {
        case .maxRecordingsReached:
            return "録音ファイル数の上限（50件）に達しました"
        case .maxDurationReached:
            return "録音時間の上限（10分）に達しました"
        case .recordingNotFound:
            return "録音ファイルが見つかりません"
        case .fileNotFound:
            return "ファイルが見つかりません"
        }
    }
}

