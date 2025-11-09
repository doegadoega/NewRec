# NewRec

iOS 18.5 以降を対象とした次世代録音・編集・文字起こしアプリケーションです。フリーミアムモデルを前提に、MVVM + Repository アーキテクチャと SwiftUI/ UIKit ハイブリッド UI を採用します。

## 現状
- ✅ 並列開発マスタープラン (`docs/parallel_plan.md`)
- 🚧 アーキテクチャ詳細・ロードマップ整備中

## スタック
- Swift 6.0+
- SwiftUI / UIKit / Combine
- AVFoundation, Speech, Core Audio, CloudKit
- LAME (外部ライブラリ), AdMob, StoreKit

## ディレクトリ構成 (暫定)
```
App/                # アプリケーション層 (SwiftUI, UIKit Wrapper)
Core/               # ドメイン・データアクセス共通モジュール
Packages/           # Swift Package 化予定の再利用可能コンポーネント
Tests/              # テスト一式 (Unit/UI/Snapshot)
Tools/              # ビルドスクリプト・CI/CD 補助
docs/               # ドキュメント類
```

## 今後の優先タスク
1. アーキテクチャ詳細ドキュメント (`docs/architecture_overview.md`) の草案作成。
2. Phase 1 の技術スパイク (録音・再生・ファイル管理) を Issue 化。
3. Xcode プロジェクト自動生成スクリプトの選定 (Tuist / XcodeGen)。
4. CI/CD 下準備 (Fastlane, GitHub Actions or Xcode Cloud)。

## ライセンス
未定。
