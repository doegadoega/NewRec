import SwiftUI
import AudioEngineKit

// Coreモジュールから型をインポート（実際のXcodeプロジェクトでは適切なモジュール名を使用）
// ここでは同じターゲット内にあると仮定

/// ライブラリ画面のView
public struct LibraryView: View {
    @StateObject private var viewModel: LibraryViewModel
    @State private var selectedRecording: RecordingMetadata?
    @State private var showingDeleteConfirmation = false
    @State private var recordingToDelete: UUID?
    @State private var showingErrorAlert = false
    @State private var playbackURL: URL?
    
    public init(repository: RecordingRepositoryProtocol) {
        let vm = LibraryViewModel(repository: repository)
        _viewModel = StateObject(wrappedValue: vm)
    }
    
    public var body: some View {
        NavigationStack {
            mainContent
                .navigationTitle("ライブラリ")
                .toolbar { toolbarContent }
        }
        .searchable(text: $viewModel.searchText, prompt: "検索")
        .task { await viewModel.loadRecordings() }
        .refreshable { await viewModel.loadRecordings() }
        .onChange(of: viewModel.errorMessage) { _, newValue in
            showingErrorAlert = (newValue != nil)
        }
        .alert("エラー", isPresented: $showingErrorAlert) {
            Button("OK") {}
        } message: {
            if let errorMessage = viewModel.errorMessage { Text(errorMessage) }
        }
        .confirmationDialog(
            "録音を削除",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("削除", role: .destructive) {
                if let id = recordingToDelete { Task { await viewModel.deleteRecording(id: id) } }
            }
            Button("キャンセル", role: .cancel) {}
        } message: { Text("この録音を削除してもよろしいですか？") }
        .sheet(item: $selectedRecording) { recording in
            playbackSheetContent(for: recording)
        }
        .onChange(of: selectedRecording?.id) { _, newValue in
            if let id = newValue {
                Task { playbackURL = try? await viewModel.getRecordingURL(id: id) }
            } else {
                playbackURL = nil
            }
        }
    }
    
    private var mainContent: some View {
        ZStack {
            if viewModel.isLoading && viewModel.recordings.isEmpty {
                ProgressView("読み込み中...")
            } else if viewModel.recordings.isEmpty {
                EmptyStateView()
            } else {
                recordingList
            }
        }
    }
    
    // MARK: - Subviews
    
    private var recordingList: some View {
        List {
            ForEach(viewModel.recordings) { recording in
                RecordingRow(
                    recording: recording,
                    viewModel: viewModel,
                    onTap: {
                        selectedRecording = recording
                    },
                    onDelete: {
                        recordingToDelete = recording.id
                        showingDeleteConfirmation = true
                    }
                )
            }
        }
        .listStyle(.insetGrouped)
    }
    
    private var sortMenu: some View {
        Menu {
            ForEach(SortOrder.allCases, id: \.self) { order in
                Button(action: { viewModel.sortOrder = order }) {
                    Text(order.rawValue)
                }
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
        }
    }
    
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            sortMenu
        }
    }
    
    @ViewBuilder
    private func playbackSheetContent(for recording: RecordingMetadata) -> some View {
        if let url = playbackURL {
            PlaybackView(
                url: url,
                recording: recording,
                playbackEngine: PlaybackEngine(sessionCoordinator: AudioSessionCoordinator())
            )
        } else {
            ProgressView("読み込み中...")
                .padding()
        }
    }
}

// MARK: - RecordingRow

private struct RecordingRow: View {
    let recording: RecordingMetadata
    let viewModel: LibraryViewModel
    let onTap: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // アイコン
                Image(systemName: "waveform")
                    .font(.title2)
                    .foregroundColor(.blue)
                    .frame(width: 44, height: 44)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Circle())
                
                // 情報
                VStack(alignment: .leading, spacing: 4) {
                    Text(recording.fileName)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    HStack(spacing: 12) {
                        Label(
                            viewModel.formatDuration(recording.duration),
                            systemImage: "clock"
                        )
                        .font(.caption)
                        .foregroundColor(.secondary)
                        
                        Label(
                            viewModel.formatFileSize(recording.fileSize),
                            systemImage: "doc"
                        )
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                    
                    Text(recording.createdAt, style: .date)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // 削除ボタン
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - EmptyStateView

private struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "waveform.circle")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            
            Text("録音がありません")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("録音タブから新しい録音を作成してください")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

