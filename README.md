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

## セットアップ

詳細なセットアップ手順は [`SETUP.md`](SETUP.md) を参照してください。

### クイックスタート

1. Xcode 16.0以上をインストール
2. `Package.swift`をXcodeプロジェクトに追加
3. `Info.plist`に`NSMicrophoneUsageDescription`を追加
4. Deployment TargetをiOS 18.5に設定
5. ビルド＆実行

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
