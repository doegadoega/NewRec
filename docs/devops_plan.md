# CI/CD & テスト方針 (初期案)

## 1. ビルドパイプライン
- **CI 基盤**: GitHub Actions (セルフホスト不要), 将来的に Xcode Cloud 併用検討。
- **ワークフロー**
  - `ci-pr.yml`: PR 作成時に実行。`tuist fetch` → `tuist generate` → `xcodebuild test` (Unit, Snapshot)。
  - `ci-nightly.yml`: 毎晩、全ターゲットのビルド + パフォーマンステスト、Lint 実行。
  - `release.yml`: main ブランチタグ付与で TestFlight 配信 (Fastlane `pilot`)。

## 2. Fastlane
- `fastlane/Fastfile`
  - `lane :setup`: tuist, bundler 等の依存インストール。
  - `lane :tests`: `xcodebuild test` 実行、結果を xcresultparser で Slack 通知。
  - `lane :beta`: ビルド + TestFlight アップロード、メタデータ更新。
- 環境変数は `.env.default` / `.env.ci` で管理、Secrets は GitHub Secrets 利用。

## 3. テスト戦略
- **Unit**: Domain/Repository/Service レイヤのロジック検証。
- **Snapshot**: SwiftUI View, UIKit コンポーネントの UI 回帰検知 (Point-Free SnapshotTesting)。
- **UI (E2E)**: XCUITest で録音→保存→再生フロー、自動バックアップ/復旧シナリオ。
- **Integration**
  - AudioEngineKit の実機テスト (CI ではスキップ、週次で手動運用)。
  - Speech/Transcription はモックを使用し、Beta で実機確認。
- **Performance**: XCTest Metrics を活用し、録音遅延 (<50ms), 波形 FPS (>60) を定点観測。

## 4. 静的解析・Lint
- SwiftLint + SwiftFormat を pre-commit と CI で実行。
- Danger (Ruby) で PR コメントにテスト結果/変更点をまとめる。

## 5. アーティファクト管理
- ビルド成果物 (xcarchive) を GitHub Actions Artifacts に保存 (14 日間)。
- ログ/メトリクスは CI ラン内で収集し、Slack へ通知。

## 6. 今後の拡張
- Xcode Cloud で自動ベンチマーク・テストフライト配信を併用。
- Firebase Test Lab / AWS Device Farm で多端末 UI テスト。
- SonarQube や Codecov によるカバレッジ・品質管理。
