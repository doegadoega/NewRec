# アーキテクチャ概要

## 1. 原則
- **MVVM + Repository**: View とビジネスロジックを分離し、データアクセスは Repository を経由。
- **マルチモジュール**: Feature ごとに Swift Package 化し、共通ロジックは Core/Packages で共有。
- **リアクティブ**: Combine/AsyncSequence を活用し、録音ステータス・文字起こし進捗などをリアクティブに反映。
- **テスト容易性**: Protocol 指向 + DI を徹底し、ユニットテスト/スナップショット/UITest を自動化。

## 2. レイヤ構造
```
Presentation (App/Features)
 ├─ View (SwiftUI) + UIKit Hosting
 └─ ViewModel (Combine/Async)
Domain (Core/*Domain)
 ├─ UseCase (Interactor)
 └─ Entity / Value Object
Data (Core/DataAccess)
 ├─ Repository Interfaces
 └─ DataSource (CloudKit, FileIO, CoreData, Network)
Platform (Packages/*Kit)
 ├─ AudioEngineKit (AVAudioEngine, Route Handling)
 ├─ TranscriptionKit (Speech Framework)
 ├─ MonetizationKit (AdMob/StoreKit)
 └─ SharedKit (Logging, Analytics, Encryption)
```

## 3. 代表的なデータフロー
1. 録音開始:
   - `RecordingView` → `RecordingViewModel.start()`
   - `RecordingUseCase.startRecording()` を呼び出し、`AudioRepository` → `AudioEngineKit` でセッション開始。
   - ViewModel はステータスを `@Published`/`AsyncStream` として View に連携。
2. リアルタイム文字起こし:
   - `TranscriptionViewModel` が `TranscriptionUseCase.observeStream()` を購読。
   - `TranscriptionRepository` が `TranscriptionKit` を利用し、文字列と信頼度をストリーム配信。
   - 結果は `TranscriptionStore` (Core Data) に保存、View に表示。
3. 広告/課金:
   - `SubscriptionViewModel` が `SubscriptionUseCase` を介して StoreKit と連携。
   - `MonetizationKit` がサブスク状態・広告表示タイミングを管理し、`FeatureFlagService` へ反映。

## 4. 主要コンポーネント
- `AudioSessionCoordinator`: AVAudioSession ライフサイクル・割り込み管理。
- `RecordingCoordinator`: 録音開始/停止/バックアップ/復旧の統合制御。
- `WaveformRenderer`: Metal + SwiftUI のリアルタイム波形描画。
- `TranscriptionPipeline`: 音声入力 → 前処理 → Speech API → 後処理 → 保存。
- `SyncManager`: iCloud/CloudKit 同期、競合解決、暗号化。
- `AppStateStore`: グローバル状態・設定・Feature Flags の集中管理。
- `AnalyticsService`: 利用状況・広告 KPI 追跡。

## 5. DI 戦略
- `ServiceLocator` (軽量) をアプリ起動で構築し、Feature Module へ注入。
- テスト時は `MockResolver` で置き換え可能とする。
- SwiftUI では `@Environment(
  .dependency)` スタイル、UIKit では初期化インジェクションを併用。

## 6. モジュール依存ルール
- 上位レイヤは下位レイヤにのみ依存 (Presentation → Domain → Data → Platform)。
- モジュール境界は `Protocols` を介した依存逆転で接続。
- Feature 間の依存は `Shared` を経由するか、イベントバス (Combine Subject) を使用。

## 7. ビルド設定
- Xcode 16 + Swift 6、iOS 18.5 以上を最低サポート。
- SPM による依存管理。LAME などバイナリ依存は `XCFramework` 化を検討。
- コンフィグ: Debug / Release / AdHoc / Enterprise。
- ビルドスクリプト: `Tools/` に Fastlane, lint, codegen を配置。

## 8. テスト体系
- Unit: UseCase/Repository/Services。
- Snapshot: SwiftUI/ViewController。
- UI: XCUITest で録音〜再生〜文字起こしの E2E を自動化。
- Performance: 3D 録音・波形描画・文字起こしの指標を XCTest Metrics で追跡。

## 9. セキュリティ/プライバシー
- Core Data/CloudKit データは AES で暗号化、鍵は Keychain。
- 文字起こしデータの自動削除ポリシー設定。
- ログはマスキング処理後に送信。

## 10. 今後のドキュメント拡張
- `docs/roadmap.md`: フェーズ別バックログとマイルストーン詳細。
- API 仕様: ローカル API・データモデルを整理。
- ADR: 重要な技術意思決定を `docs/adr/` に記録予定。
