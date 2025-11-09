# NewRec プロジェクトセットアップガイド

## 前提条件

- Xcode 16.0以上
- iOS 18.5以上をターゲットとするデバイスまたはシミュレーター
- Swift 6.0

## セットアップ手順

### 1. Xcodeプロジェクトの作成

1. Xcodeを開き、「Create a new Xcode project」を選択
2. 「iOS」→「App」を選択
3. 以下の情報を入力：
   - Product Name: `NewRec`
   - Interface: `SwiftUI`
   - Language: `Swift`
   - Storage: `None`（後でCore Dataを追加）

### 2. Swift Packageの統合

1. Xcodeで「File」→「Add Package Dependencies...」を選択
2. ローカルの`Package.swift`を追加（または、各パッケージを個別に追加）

### 3. モジュールの追加

以下のモジュールをプロジェクトに追加：

- `AudioEngineKit` (Packages/AudioEngineKit)
- `Core/DataAccess`
- `Core/AudioEngine`
- `App/Features/Recording`
- `App/Application`

### 4. Info.plistの設定

`Info.plist`に以下のキーを追加：

```xml
<key>NSMicrophoneUsageDescription</key>
<string>このアプリは録音機能を使用するためにマイクへのアクセスが必要です。</string>
```

### 5. ビルド設定

- Deployment Target: iOS 18.5
- Swift Language Version: Swift 6

## Cursor/VSCodeでの開発環境

**重要**: CursorまたはVSCodeを使用して開発する場合は、[`.vscode/CURSOR_SETUP.md`](.vscode/CURSOR_SETUP.md)を参照してください。

主な設定：
- `.vscode/launch.json`: デバッガー設定
- `.vscode/settings.json`: エディタ設定
- Sweetpad拡張機能: Xcodeプロジェクトのビルド・実行
- Xcode Build Server: SourceKit-LSPの統合

## 開発フロー

### Phase 1の実装状況

- ✅ AudioSessionCoordinator: AVAudioSessionの管理
- ✅ RecordingEngine: 録音機能の実装
- ✅ PlaybackEngine: 再生機能の実装
- ✅ RecordingRepository: ファイル管理の実装
- ✅ RecordingView: 録音UIのワイヤーフレーム
- ✅ RecordingViewModel: MVVMパターンの実装

### 次のステップ

1. LibraryViewの実装（ファイル一覧表示）
2. 自動バックアップ機能の実装
3. ユニットテストの追加
4. UIテストの追加

## トラブルシューティング

### マイクの権限エラー

- Info.plistに`NSMicrophoneUsageDescription`が設定されているか確認
- シミュレーターではなく実機でテストすることを推奨

### ビルドエラー

- Swift Packageの依存関係を確認
- `swift package resolve`を実行

## 参考資料

- [並列開発マスタープラン](docs/parallel_plan.md)
- [アーキテクチャ概要](docs/architecture_overview.md)
- [Phase 1 Issue一覧](docs/issues_phase1.md)
- [Cursor設定ガイド](.vscode/CURSOR_SETUP.md)

