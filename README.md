# NewRec

iOS 18.5 以降を対象とした次世代録音・編集・文字起こしアプリケーションです。フリーミアムモデルを前提に、MVVM + Repository アーキテクチャと SwiftUI/ UIKit ハイブリッド UI を採用します。

## 現状

- ✅ 並列開発マスタープラン (`docs/parallel_plan.md`)
- ✅ アーキテクチャ詳細・ロードマップ整備
- ✅ Phase 1 MVP実装完了（録音・再生・ファイル管理の基盤）

## スタック

- Swift 6.0+
- SwiftUI / UIKit / Combine
- AVFoundation, Speech, Core Audio, CloudKit
- LAME (外部ライブラリ), AdMob, StoreKit

## ディレクトリ構成

```
App/                # アプリケーション層 (SwiftUI, UIKit Wrapper)
  ├── Features/
  │   └── Recording/    # 録音機能
  └── NewRecApp.swift   # エントリーポイント
Core/               # ドメイン・データアクセス共通モジュール
  ├── AudioEngine/      # 再生エンジン
  └── DataAccess/      # データアクセス層
Packages/           # Swift Package 化予定の再利用可能コンポーネント
  └── AudioEngineKit/  # オーディオエンジン
Tests/              # テスト一式 (Unit/UI/Snapshot)
Tools/              # ビルドスクリプト・CI/CD 補助
docs/               # ドキュメント類
```

## Phase 1 実装状況

### ✅ 完了項目

- **AudioSessionCoordinator**: AVAudioSessionのライフサイクル・割り込み管理
- **RecordingEngine**: 録音機能（開始/停止/一時停止/再開）
- **PlaybackEngine**: 再生機能（開始/停止/一時停止/シーク）
- **RecordingRepository**: ファイル管理（保存/取得/削除、10分/50ファイル制限）
- **RecordingView**: 録音UIワイヤーフレーム
- **RecordingViewModel**: MVVMパターンの実装

詳細は [`docs/phase1_implementation_summary.md`](docs/phase1_implementation_summary.md) を参照してください。

## 動作確認

動作確認を開始するには、以下のいずれかの方法を使用してください：

### 方法1: セットアップスクリプトを使用（推奨）

```bash
./setup.sh
```

### 方法2: Tuistを使用

```bash
brew install tuist
tuist generate
open NewRec.xcworkspace
```

### 方法3: 手動でXcodeプロジェクトを作成

詳細は [`MANUAL_SETUP.md`](MANUAL_SETUP.md) を参照してください。

**クイックスタートガイド**: [`QUICK_START.md`](QUICK_START.md)

## セットアップ

### クイックスタート

#### Xcodeプロジェクトを使用する場合

1. Xcode 16.0以上をインストール
2. `Package.swift`をXcodeプロジェクトに追加
3. `Info.plist`に`NSMicrophoneUsageDescription`を追加
4. Deployment TargetをiOS 18.5に設定
5. ビルド＆実行

#### Tuistを使用する場合（推奨）

1. Tuistをインストール: `brew install tuist`
2. プロジェクトを生成: `tuist generate`
3. `NewRec.xcworkspace`を開く
4. ビルド＆実行

詳細は [`Tuist/README.md`](Tuist/README.md) を参照してください。

### Cursor/VSCodeでの開発

**CursorまたはVSCodeを使用する場合**は、[`.vscode/CURSOR_SETUP.md`](.vscode/CURSOR_SETUP.md)を参照してください。

主な機能：
- AI自動補完（Cursor Tab）
- インライン編集（`Cmd+K`）
- チャット機能（`Cmd+L`）
- Sweetpadによるビルド・実行・デバッグ
- SourceKit-LSP統合

参考: [How to use Cursor for iOS development](https://dimillian.medium.com/how-to-use-cursor-for-ios-development-54b912c23941)

## 次のステップ

### Phase 1の残タスク

1. LibraryViewModelの実装（ファイル一覧表示）
2. PlaybackViewの実装（再生UI）
3. 自動バックアップ機能
4. ユニットテスト・UIテスト

### Phase 2以降

- 波形表示・倍速再生
- ダイヤルUI・プリセット
- 文字起こし・MP3変換
- 広告・課金機能

詳細は [`docs/roadmap.md`](docs/roadmap.md) を参照してください。

## ライセンス

未定。
