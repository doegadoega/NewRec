import SwiftUI
import Combine
import AudioEngineKit

/// 再生画面のView
public struct PlaybackView: View {
    let url: URL
    let recording: RecordingMetadata
    @StateObject private var playbackEngine: PlaybackEngine
    @Environment(\.dismiss) private var dismiss
    
    @State private var isPlaying = false
    @State private var currentTime: TimeInterval = 0.0
    @State private var duration: TimeInterval = 0.0
    @State private var isDragging = false
    @State private var cancellables = Set<AnyCancellable>()
    
    public init(
        url: URL,
        recording: RecordingMetadata,
        playbackEngine: PlaybackEngine
    ) {
        self.url = url
        self.recording = recording
        _playbackEngine = StateObject(wrappedValue: playbackEngine)
    }
    
    public var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                // 録音情報
                VStack(spacing: 8) {
                    Text(recording.fileName)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Text(recording.createdAt, style: .date)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // 時間表示
                HStack {
                    Text(formatTime(currentTime))
                        .font(.system(size: 16, weight: .medium, design: .monospaced))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(formatTime(duration))
                        .font(.system(size: 16, weight: .medium, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                
                // シークバー
                Slider(
                    value: Binding(
                        get: { currentTime },
                        set: { newValue in
                            if !isDragging {
                                playbackEngine.seek(to: newValue)
                            }
                            currentTime = newValue
                        }
                    ),
                    in: 0...max(duration, 1)
                ) { editing in
                    isDragging = editing
                    if !editing {
                        playbackEngine.seek(to: currentTime)
                    }
                }
                .padding(.horizontal)
                
                // コントロールボタン
                HStack(spacing: 40) {
                    // 停止ボタン
                    Button(action: {
                        playbackEngine.stop()
                        dismiss()
                    }) {
                        Image(systemName: "stop.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Color.red)
                            .clipShape(Circle())
                    }
                    
                    // 再生/一時停止ボタン
                    Button(action: {
                        if isPlaying {
                            playbackEngine.pause()
                        } else {
                            do {
                                try playbackEngine.play(url: url)
                                // 再生開始後にdurationを更新
                                Task { @MainActor in
                                    try? await Task.sleep(nanoseconds: 500_000_000) // 0.5秒待つ
                                    duration = playbackEngine.duration
                                }
                            } catch {
                                // エラーハンドリング
                                print("Playback error: \(error)")
                            }
                        }
                    }) {
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(Color.blue)
                            .clipShape(Circle())
                    }
                }
                .padding(.bottom, 40)
            }
            .padding()
            .navigationTitle("再生")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                setupBindings()
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func setupBindings() {
        // 再生状態の監視
        playbackEngine.playbackState
            .receive(on: DispatchQueue.main)
            .sink { state in
                switch state {
                case .playing:
                    isPlaying = true
                case .paused, .stopped, .idle:
                    isPlaying = false
                case .error(let error):
                    print("Playback error: \(error)")
                    isPlaying = false
                }
            }
            .store(in: &cancellables)
        
        // 再生位置の監視
        playbackEngine.currentTime
            .receive(on: DispatchQueue.main)
            .sink { time in
                if !isDragging {
                    currentTime = time
                }
                // durationも定期的に更新
                duration = playbackEngine.duration
            }
            .store(in: &cancellables)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

