import SwiftUI
@preconcurrency import AudioEngineKit

// Coreモジュールから型をインポート（実際のXcodeプロジェクトでは適切なモジュール名を使用）
// ここでは同じターゲット内にあると仮定

@main
struct NewRecApp: App {
    @StateObject private var sessionCoordinator = AudioSessionCoordinator()
    private let repository: RecordingRepositoryProtocol
    @State private var recoveredRecordingURL: URL?
    @State private var showingRecoveryAlert = false
    
    init() {
        // リポジトリの初期化
        do {
            self.repository = try RecordingRepository()
        } catch {
            // 本番環境ではfatalErrorを避け、適切なエラーハンドリングを実装
            // 現時点ではログに記録し、フォールバック処理を試みる
            debugPrint("Failed to initialize RecordingRepository: \(error)")
            // フォールバック: 一時的なディレクトリを使用
            do {
                let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("NewRecFallback")
                self.repository = try RecordingRepository(recordingsDirectory: tempDir)
            } catch {
                // これも失敗した場合は、アプリ起動を続行できないためfatalError
                fatalError("Failed to initialize RecordingRepository with fallback: \(error)")
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(
                sessionCoordinator: sessionCoordinator,
                repository: repository
            )
            .alert("復旧可能な録音が見つかりました", isPresented: $showingRecoveryAlert) {
                Button("復旧する") {
                    if let url = recoveredRecordingURL {
                        Task {
                            await recoverRecording(url: url)
                        }
                    }
                }
                Button("破棄する", role: .destructive) {
                    recoveredRecordingURL = nil
                }
            } message: {
                Text("前回のセッションで録音が中断されました。復旧しますか？")
            }
            .task {
                await attemptCrashRecovery()
            }
        }
    }
    
    // MARK: - Private Methods
    
    @MainActor
    private func attemptCrashRecovery() async {
        do {
            let backupCoordinator = try RecordingBackupCoordinator()
            if let recoveredURL = backupCoordinator.attemptRecovery() {
                recoveredRecordingURL = recoveredURL
                showingRecoveryAlert = true
            }
        } catch {
            // 復旧に失敗した場合は無視
            debugPrint("Recovery attempt failed: \(error)")
        }
    }
    
    @MainActor
    private func recoverRecording(url: URL) async {
        do {
            // リポジトリに保存
            let metadata = try await repository.saveRecording(from: url)
            print("Recording recovered: \(metadata.fileName)")
            
            // バックアップをクリア
            let backupCoordinator = try RecordingBackupCoordinator()
            try backupCoordinator.clearAllBackups()
            
            recoveredRecordingURL = nil
        } catch {
            debugPrint("Recovery failed: \(error)")
        }
    }
}

struct ContentView: View {
    let sessionCoordinator: AudioSessionCoordinator
    let repository: RecordingRepositoryProtocol
    
    var body: some View {
        TabView {
            RecordingTab(
                sessionCoordinator: sessionCoordinator,
                repository: repository
            )
            .tabItem {
                Label("録音", systemImage: "mic.fill")
            }
            
            LibraryTab(repository: repository)
                .tabItem {
                    Label("ライブラリ", systemImage: "folder.fill")
                }
            
            SettingsTab()
                .tabItem {
                    Label("設定", systemImage: "gearshape.fill")
                }
        }
    }
}

struct RecordingTab: View {
    let sessionCoordinator: AudioSessionCoordinator
    let repository: RecordingRepositoryProtocol
    
    var body: some View {
        NavigationView {
            RecordingView(
                recordingEngine: RecordingEngine(sessionCoordinator: sessionCoordinator),
                sessionCoordinator: sessionCoordinator,
                repository: repository
            )
            .navigationTitle("録音")
        }
    }
}

struct LibraryTab: View {
    let repository: RecordingRepositoryProtocol
    
    var body: some View {
        LibraryView(repository: repository)
    }
}

struct SettingsTab: View {
    var body: some View {
        NavigationView {
            Text("設定（実装予定）")
                .navigationTitle("設定")
        }
    }
}

