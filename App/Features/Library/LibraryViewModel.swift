import Combine
import Foundation

/// ライブラリ画面のViewModel
@MainActor
public final class LibraryViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published public private(set) var recordings: [RecordingMetadata] = []
    @Published public private(set) var isLoading = false
    @Published public private(set) var errorMessage: String?
    @Published public var sortOrder: SortOrder = .dateDescending
    @Published public var searchText: String = ""
    
    // MARK: - Private Properties
    
    private let repository: RecordingRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    public init(repository: RecordingRepositoryProtocol) {
        self.repository = repository
        
        // ソート順変更を監視
        $sortOrder
            .sink { [weak self] _ in
                Task { @MainActor in
                    await self?.loadRecordings()
                }
            }
            .store(in: &cancellables)
        
        // 検索テキスト変更を監視
        $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                Task { @MainActor in
                    await self?.loadRecordings()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    
    /// 録音ファイル一覧を読み込む
    @MainActor
    public func loadRecordings() async {
        isLoading = true
        errorMessage = nil
        
        do {
            var allRecordings = try await repository.getAllRecordings()
            
            // 検索フィルタ
            if !searchText.isEmpty {
                allRecordings = allRecordings.filter { recording in
                    recording.fileName.localizedCaseInsensitiveContains(searchText)
                }
            }
            
            // ソート
            recordings = sortRecordings(allRecordings, order: sortOrder)
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    /// 録音ファイルを削除
    /// - Parameter id: 削除する録音のID
    @MainActor
    public func deleteRecording(id: UUID) async {
        do {
            try await repository.deleteRecording(id: id)
            await loadRecordings()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    /// 録音ファイルのURLを取得
    /// - Parameter id: 録音のID
    /// - Returns: ファイルのURL（存在しない場合はnil）
    public func getRecordingURL(id: UUID) async throws -> URL? {
        return try await repository.getRecordingURL(id: id)
    }
    
    /// ファイルサイズをフォーマット
    /// - Parameter bytes: バイト数
    /// - Returns: フォーマットされた文字列（例: "1.5 MB"）
    public func formatFileSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
    
    /// 録音時間をフォーマット
    /// - Parameter duration: 秒数
    /// - Returns: フォーマットされた文字列（例: "01:23"）
    public func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // MARK: - Private Methods
    
    private func sortRecordings(_ recordings: [RecordingMetadata], order: SortOrder) -> [RecordingMetadata] {
        switch order {
        case .dateDescending:
            return recordings.sorted { $0.createdAt > $1.createdAt }
        case .dateAscending:
            return recordings.sorted { $0.createdAt < $1.createdAt }
        case .nameAscending:
            return recordings.sorted { $0.fileName < $1.fileName }
        case .nameDescending:
            return recordings.sorted { $0.fileName > $1.fileName }
        case .durationDescending:
            return recordings.sorted { $0.duration > $1.duration }
        case .durationAscending:
            return recordings.sorted { $0.duration < $1.duration }
        }
    }
}

// MARK: - SortOrder

public enum SortOrder: String, CaseIterable {
    case dateDescending = "日付（新しい順）"
    case dateAscending = "日付（古い順）"
    case nameAscending = "名前（昇順）"
    case nameDescending = "名前（降順）"
    case durationDescending = "時間（長い順）"
    case durationAscending = "時間（短い順）"
}

