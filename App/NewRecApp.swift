import SwiftUI
@preconcurrency import AudioEngineKit

// Coreモジュールから型をインポート（実際のXcodeプロジェクトでは適切なモジュール名を使用）
// ここでは同じターゲット内にあると仮定

@main
struct NewRecApp: App {
    @StateObject private var sessionCoordinator = AudioSessionCoordinator()
    private let repository: RecordingRepositoryProtocol
    
    init() {
        // リポジトリの初期化（エラーハンドリングが必要な場合は適切に処理）
        do {
            self.repository = try RecordingRepository()
        } catch {
            fatalError("Failed to initialize RecordingRepository: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(
                sessionCoordinator: sessionCoordinator,
                repository: repository
            )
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
        NavigationView {
            Text("ライブラリ（実装予定）")
                .navigationTitle("ライブラリ")
        }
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

