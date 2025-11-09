# ストリーム担当割り当て & キックオフ計画

## 1. 担当アサイン
| ストリーム | リード | サポート | 主な責務 |
| --- | --- | --- | --- |
| Stream A: Audio Core & Session | 山田 (Audio Lead) | 佐藤 | AVAudioEngine/Session 制御、バックアップ、3D 録音基盤 |
| Stream B: Transcription & AI | 鈴木 (NLP Lead) | 陳 | Speech Framework、Apple Intelligence、辞書管理 |
| Stream C: UI/UX & Interaction | 田中 (UI/UX Lead) | 高橋 | SwiftUI/ダイヤル UI/デザインシステム |
| Stream D: Data & Cloud | 斎藤 (Backend Lead) | 中村 | Core Data/CloudKit、暗号化、同期 |
| Stream E: Monetization & Growth | 井上 (PM) | 木村 | 広告、課金、KPI 設計 |
| Stream F: DevOps & Quality | 渡辺 (QA Lead) | 伊藤 | CI/CD、テスト自動化、アクセシビリティ |

## 2. キックオフ Agenda (Day 0)
1. 目的共有 (10 分)
2. Phase 1 スコープ確認 (`docs/issues_phase1.md`) (20 分)
3. ツールチェーン紹介 (Tuist, Fastlane, GH Actions) (15 分)
4. ストリーム別ブレイクアウト (30 分)
5. リスク・依存関係洗い出し (10 分)
6. アクションアイテム合意と次回スタンドアップ設定 (5 分)

## 3. コミュニケーション運用
- デイリースタンドアップ (10:00 JST, 15 分)
- 週次シンク (金曜, 30 分): Phase 進捗レビュー & KPI
- Slack チャンネル
  - `#newrec-core`, `#newrec-ui`, `#newrec-ai`, `#newrec-qa`, `#newrec-growth`
- ドキュメント共有: Notion + Git リポジトリ (`docs/`)

## 4. 初期アクション
- 各リードは担当 Issue のトリアージとメンバー割り当てを 24 時間以内に完了。
- Stream F は CI テンプレートを PR で提示。
- Stream A/B/C は Phase 1 スパイクを次営業日までに着手。
- 全員: `tuist` 環境構築手順に従いローカルセットアップ。

## 5. 成果物チェックリスト (Week 1 終了時)
- Recording/Playback 基本フローの PoC デモ
- ファイル保存 & 復旧フローの検証結果
- CI ワークフローのベース実行結果 (Unit テスト)
- リスクログ & ブロッカーリスト更新
