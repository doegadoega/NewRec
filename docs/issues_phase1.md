# Phase 1 技術スパイク Issue 一覧

> 目的: 録音・再生・ファイル管理の MVP を成立させるため、着手可能なタスクを Issue 化して即時並列稼働できる状態にする。

## Epic: MVP 音声基盤 (P1-AUDIO)
- **P1-AUDIO-1**: `AudioSessionCoordinator` のプロトタイプ実装
  - AVAudioSession カテゴリ設定 (record, playAndRecord)
  - 割り込み/ルート変更通知のハンドリング調査
  - iOS 18.5 の追加 API 差分調査
- **P1-AUDIO-2**: `RecordingEngine` スパイク (AVAudioEngine or AVAudioRecorder 比較)
  - 録音開始/停止/一時停止
  - 入力レベル取得 (メーター)
  - 一時ファイル保存ワークフロー
- **P1-AUDIO-3**: 自動バックアップ実験
  - 録音中の一時ファイル定期書き出し
  - クラッシュ復旧シナリオ検証

## Epic: 録音 UI (P1-UI)
- **P1-UI-1**: `RecordingView` ワイヤーフレーム
  - SwiftUI の基本 UI (録音ボタン・タイマー・レベルメーター)
  - Combine/AsyncStream を用いた状態バインディング
- **P1-UI-2**: UIKit ブリッジ PoC
  - UIViewControllerRepresentable で UIKit コンポーネント埋め込み
  - 触覚フィードバック確認

## Epic: ファイル管理 (P1-LIB)
- **P1-LIB-1**: `RecordingRepository` プロトタイプ
  - 音声ファイル保存先設計 (`Library/Recordings`)
  - メタデータ管理方針 (Core Data vs JSON)
- **P1-LIB-2**: `LibraryViewModel` スケルトン
  - 一覧表示用モデル・ソート/フィルタ仕様の洗い出し
  - 10 分/50 ファイル制限ロジックの検証

## Epic: 再生機能 (P1-PLAY)
- **P1-PLAY-1**: `PlaybackEngine` スパイク
  - AVPlayer vs AVAudioEngine の選定
  - シーク/倍速再生の可能性調査 (Phase 2 への布石)
- **P1-PLAY-2**: `PlaybackView` モック
  - 再生/一時停止 UI とステータス同期

## Epic: テスト基盤 (P1-QA)
- **P1-QA-1**: Unit Test テンプレート整備
  - 音声エンジンのモック戦略
  - XCTExpectations での非同期テスト手法
- **P1-QA-2**: UITest スケルトン
  - 録音開始→停止→保存フローの UI 自動化検証

## 付随タスク
- Issue テンプレート作成 (`.github/ISSUE_TEMPLATE/feature.yml` など)
- タスク共通定義: ラベル (`phase1`, `spike`, `audio`, `ui`, `library`)

## 次のアクション
1. 上記 Issue を GitHub/Project 管理ツールへ登録。
2. 各ストリーム Lead が担当者を割り当て、即日着手。
3. デイリースタンドアップでステータス共有、ブロッカーを除去。
