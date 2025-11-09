# 並列開発マスタープラン

## 1. 目的
- iOS 18.5 以降を対象とした業務用レベルの録音・編集・文字起こしアプリ「NewRec」を、爆速かつ並列開発で構築する。
- MVVM + Repository 構成を基盤とし、SwiftUI と UIKit のハイブリッド UI に対応する。
- Phase 1〜12 のロードマップを前提に、依存関係を最小化したストリーム分割とリリース計画を提示する。

## 2. システム分割
| レイヤ | モジュール例 | 主な責務 |
| --- | --- | --- |
| Domain 層 | `RecordingDomain`, `TranscriptionDomain`, `SubscriptionDomain` | ビジネスロジック、ユースケース、エンティティ定義 |
| Data 層 | `AudioRepository`, `TranscriptionRepository`, `SubscriptionRepository` | データ取得・保存、CloudKit・ローカルストレージ、広告・課金連携 |
| Platform 層 | `AudioEngineKit`, `SpeechService`, `AdService`, `PurchaseService` | AVFoundation/Speech/StoreKit 等 OS API ラッパー |
| Presentation 層 | `Recording`, `Library`, `Playback`, `Settings`, `Premium` Feature Modules | SwiftUI View + ViewModel、UIKit ブリッジ |
| Shared | `DesignSystem`, `AppState`, `Logger`, `Analytics` | 横断的機能 |

## 3. 並列開発ストリーム
- **Stream A: Audio Core & Session Management**
  - AVAudioEngine 拡張、3D 空間オーディオ、ルート変更制御。
  - Phase 1, 2, 4, 5, 8 の基盤を担当。
- **Stream B: Transcription & AI Processing**
  - Speech Framework、Apple Intelligence、専門辞書管理。
  - Phase 4, 8 に直結。
- **Stream C: UI/UX & Interaction**
  - SwiftUI ベースの画面群、ダイヤル UI、波形可視化。
  - Phase 1, 2, 3, 7, 9, 11 を牽引。
- **Stream D: Data & Cloud Infrastructure**
  - Core Data/CloudKit 設計、暗号化、バックアップ、iCloud 同期。
  - Phase 1, 4, 5, 8, 12 で横断的に活躍。
- **Stream E: Monetization & Growth**
  - 広告統合、サブスクリプション、プレミアム誘導。
  - Phase 7, 8, 9 を中心に着手。
- **Stream F: DevOps & Quality**
  - CI/CD、テスト自動化、メトリクス、アクセシビリティ検証。
  - 全フェーズで継続的に支援。

## 4. フェーズ別ゴール & 依存関係
| Phase | マイルストーン | 依存ストリーム |
| --- | --- | --- |
| 1 | MVP 録音/再生 + ファイル管理 | A, C, D |
| 2 | 波形・倍速・形式選択 | A, C |
| 3 | プロ向け UI (ダイヤル/プリセット) | A, C |
| 4 | 文字起こし、MP3、エフェクト、3D 録音 | A, B, C, D |
| 5 | デバイス連携・クラッシュ耐性 | A, D |
| 7 | 広告・課金・制限 | C, E |
| 8 | Siri/AI/共有/iCloud 強化 | B, C, D, E |
| 9 | ソーシャル・コラボ | C, E |
| 11 | アクセシビリティ | C, F |
| 12 | Vision Pro 拡張 | A, C, D |

## 5. タイムライン目安 (重複期間あり) 
1. **Week 0-1**: 仕様凍結、アーキテクチャとプロジェクトテンプレート作成 (Streams A,C,D,F)
2. **Week 1-4**: Phase 1 完了、内部テスト (A,C,D)
3. **Week 3-6**: Phase 2/3 並行開発、波形・UI 拡張 (A,C)
4. **Week 4-8**: Phase 4 着手、Transcription/AI/3D (A,B,C,D)
5. **Week 6-10**: Phase 5 & Quality hardening (A,D,F)
6. **Week 8-12**: Phase 7/8/9 に向けた成長施策 (B,C,E,F)
7. **Week 12+**: Phase 11/12、Vision Pro 対応 (A,C,D,F)

## 6. チームロール例
- Tech Lead (横断): アーキ統括、コードレビュー、CI 整備。
- Audio Lead (Stream A): AVFoundation/3D オーディオ。
- NLP Lead (Stream B): Speech/AI ワークフロー。
- UI/UX Lead (Stream C): SwiftUI/デザインシステム。
- Backend & Cloud Lead (Stream D): データ層・同期。
- Monetization PM (Stream E): 広告/課金/KPI 管理。
- QA Lead (Stream F): テスト設計、自動化、アクセシビリティ。

## 7. リポジトリテンプレート案
```
.
├── App/
│   ├── NewRecApp.swift
│   ├── Application/
│   ├── Features/
│   │   ├── Recording/
│   │   ├── Playback/
│   │   ├── Library/
│   │   ├── Settings/
│   │   └── Premium/
│   ├── Shared/
│   └── Resources/
├── Core/
│   ├── AudioEngine/
│   ├── Transcription/
│   ├── DataAccess/
│   └── Monetization/
├── Packages/
│   ├── AudioEngineKit/
│   ├── WaveformKit/
│   ├── TranscriptionKit/
│   └── MonetizationKit/
├── Tests/
├── Tools/
└── docs/
    ├── parallel_plan.md
    ├── architecture_overview.md
    └── roadmap.md
```

## 8. 優先バックログ (抜粋)
1. プロジェクト初期化 (Swift Package + Xcodeproj) 自動化スクリプト。
2. `AudioEngineKit`: 録音セッション管理 + ルート変更ハンドラ。
3. `WaveformKit`: Metal/SwiftUI 対応のリアルタイム波形レンダラ。
4. `RecordingFeature`: MVVM での録音 UI & 状態管理。
5. `LibraryFeature`: Core Data/CloudKit ブリッジ構築。
6. `TranscriptionKit`: Speech Framework ラッパーと辞書管理。
7. `MonetizationKit`: AdMob/StoreKit 統合 + フリーミアム制御。
8. 自動テスト基盤 (ユニット/スナップショット/UITests)。

## 9. リスクと対策
- **高負荷音声処理**: Metal/Accelerate 最適化 + バックグラウンド優先度制御。
- **法的制約 (通話録音)**: 地域別フラグ・同意 UI、機能ゲーティング。
- **広告 SDK 連携**: 早期 POC とプライバシー指針遵守。
- **Apple Intelligence 依存**: OS バージョン検出とフォールバック API を準備。
- **Vision Pro**: 共通ロジックを Swift Package 化し、UI レイヤのみ分離。

## 10. 次のアクション
1. `architecture_overview.md` にレイヤ/依存関係詳細をまとめる。
2. SwiftPM + Tuist もしくは XcodeGen でマルチモジュール化する仕込みを行う。
3. CI (Xcode Cloud or GitHub Actions) 用ワークフローファイル案を作成。
4. 各ストリームのキックオフタスクを Issue 化し、同時着手可能な状態にする。
