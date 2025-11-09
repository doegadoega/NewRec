# プロジェクト生成ツール選定

## 候補
- **Tuist**
  - 特徴: 宣言的 DSL、モジュール分割の自動化、生成 + キャッシュ、CI 連携に強い。
  - 利点: Vision Pro など複数プラットフォーム対応が容易、`tuist graph` で依存可視化、テンプレート機能で新規モジュール作成が高速。
  - 懸念: ビルドコマンド `tuist generate` 依存、チームへのオンボーディングが必要。
- **XcodeGen**
  - 特徴: YAML ベースのプロジェクト定義、生成処理がシンプル。
  - 利点: 学習コストが低く既存スクリプトと相性が良い。
  - 懸念: Vision Pro などマルチターゲット構成の管理が複雑になりがち、テンプレート柔軟性は Tuist に劣る。

## 決定: **Tuist 採用**
- 理由
  - マルチモジュール & 複数プラットフォーム (iOS + visionOS) の拡張性。
  - プラグイン/テンプレートで Feature モジュール追加を自動化。
  - `tuist clean`, `tuist cache` でビルド時間を短縮し、CI でも同一コマンドを利用可能。
  - Swift 6 対応とドキュメント整備が進んでいる。

## 初期セットアップ計画
1. Tuist CLI インストール (.mint / Homebrew)。
2. `tuist init --platform ios` でベース生成。
3. `ProjectDescriptionHelpers` を活用し、共通設定 (BundleID, DeploymentTarget, Signing) を集約。
4. モジュールテンプレート (`tuist scaffold feature --name Recording`) を定義。
5. CI からの `tuist fetch`, `tuist generate` 実行手順を整理。

## 次アクション
- `Tools/tuist/Config.swift` に組織共通設定を記述。
- `App`, `Core`, `Packages` 用の `Project.swift` を作成し、依存グラフを明確化。
- 開発者向けセットアップ手順を README に追記。
