import SwiftUI
@preconcurrency import AudioEngineKit

/// 録音画面のView（ワイヤーフレーム）
public struct RecordingView: View {
    @StateObject private var viewModel: RecordingViewModel
    @State private var alertMessage: String? = nil
    
    public init(
        recordingEngine: RecordingEngineProtocol,
        sessionCoordinator: AudioSessionCoordinator,
        repository: RecordingRepositoryProtocol
    ) {
        _viewModel = StateObject(
            wrappedValue: RecordingViewModel(
                recordingEngine: recordingEngine,
                sessionCoordinator: sessionCoordinator,
                repository: repository
            )
        )
    }
    
    public var body: some View {
        VStack(spacing: 32) {
            // 録音時間表示
            Text(formatDuration(viewModel.recordingDuration))
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundColor(.primary)
            
            // 入力レベルメーター
            LevelMeterView(level: viewModel.inputLevel)
                .frame(height: 100)
            
            // 録音ボタン
            RecordingButton(
                isRecording: viewModel.isRecording,
                isPaused: viewModel.isPaused,
                onStart: { viewModel.startRecording() },
                onStop: { Task { await viewModel.stopRecording() } },
                onPause: { viewModel.pauseRecording() },
                onResume: { viewModel.resumeRecording() }
            )
            
            Spacer()
        }
        .padding()
        .alert("エラー", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { _ in
                // ViewModel側で自動的にクリアされるため、ここでは何もしない
                // ユーザーがアラートを閉じた場合も、ViewModelのタイマーで自動的にクリアされる
            }
        )) {
            Button("OK") {
                // ViewModel側で自動的にクリアされるため、ここでは何もしない
            }
        } message: {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

/// レベルメーターView
private struct LevelMeterView: View {
    let level: Float
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 2) {
                ForEach(0..<20, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(colorForLevel(index))
                        .frame(width: (geometry.size.width - 38) / 20)
                }
            }
        }
    }
    
    private func colorForLevel(_ index: Int) -> Color {
        let threshold = Float(index) / 20.0
        if level >= threshold {
            if index < 14 {
                return .green
            } else if index < 17 {
                return .yellow
            } else {
                return .red
            }
        } else {
            return .gray.opacity(0.3)
        }
    }
}

/// 録音ボタン
private struct RecordingButton: View {
    let isRecording: Bool
    let isPaused: Bool
    let onStart: () -> Void
    let onStop: () -> Void
    let onPause: () -> Void
    let onResume: () -> Void
    
    var body: some View {
        HStack(spacing: 24) {
            if isRecording {
                // 停止ボタン
                Button(action: onStop) {
                    Image(systemName: "stop.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                        .frame(width: 80, height: 80)
                        .background(Color.red)
                        .clipShape(Circle())
                }
                
                // 一時停止/再開ボタン
                Button(action: isPaused ? onResume : onPause) {
                    Image(systemName: isPaused ? "play.fill" : "pause.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(Color.blue)
                        .clipShape(Circle())
                }
            } else {
                // 録音開始ボタン
                Button(action: onStart) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                        .frame(width: 80, height: 80)
                        .background(Color.red)
                        .clipShape(Circle())
                }
            }
        }
    }
}
