# Cursor/VSCode 用 iOS開発環境セットアップガイド

このガイドは、[Cursor for iOS development](https://dimillian.medium.com/how-to-use-cursor-for-ios-development-54b912c23941) の記事に基づいて、NewRecプロジェクトでCursorを使用するための設定手順です。

## 前提条件

- macOS
- Xcode 16.0以上がインストールされていること
- Homebrewがインストールされていること

## セットアップ手順

### 1. 必要なツールのインストール

以下のコマンドをターミナルで実行してください：

```bash
# Xcode Build Server（SourceKit-LSPをCursorで使用するため）
brew install xcode-build-server

# xcodebuildの出力を整形するツール
brew install xcbeautify

# Swiftコードフォーマッター
brew install swiftformat
```

### 2. Cursor拡張機能のインストール

Cursorを開き、Extensionsタブ（`Cmd+Shift+X`）から以下をインストール：

#### Swift Language Support
- 拡張機能名: **Swift**
- 提供元: Swift Server Work Group
- 機能: Swiftのシンタックスハイライトと言語機能

#### Sweetpad
- 拡張機能名: **Sweetpad**
- 提供元: Sweetpad
- 機能: Xcodeプロジェクトのビルド・実行・デバッグをCursor内で実行

### 3. Build Server設定の生成

1. Cursorでコマンドパレットを開く（`Cmd+Shift+P`）
2. 以下を実行：
   ```
   Sweetpad: Generate Build Server Config
   ```
3. これにより、プロジェクトルートに`buildServer.json`が作成されます

### 4. プロジェクトのビルド

1. コマンドパレットから `Sweetpad: Build & Run` を実行
2. または、Sweetpadタブ（サイドバー）からターゲットを選択して実行
3. **重要**: この時点で少なくとも一度ビルドを実行することで、autocomplete、jump to definitionなどの機能が有効になります

### 5. デバッガーの設定

`.vscode/launch.json`が既に作成されています。これにより：

- `F5`キーでデバッガーをアタッチ
- ブレークポイントの設定
- 変数のインスペクション
- コールスタックの確認

など、Xcodeと同等のデバッグ機能が使用できます。

## Cursorの主要機能

### 1. Cursor Tab（AI自動補完）

コードを書いていると、Cursorが次の編集を予測して提案します。プロジェクトのコンテキストを理解しているため、非常に正確な補完が可能です。

- **Tabキー**: 提案を適用
- プロジェクト全体のコンテキストを理解
- コードスタイルに合わせた提案

### 2. Inline Edit（`Cmd+K`）

空行で`Cmd+K`を押すと、プロンプトからコードを生成できます。既存のコード行で`Cmd+K`を押すと、そのコードをコンテキストに含めてリファクタリングなどが可能です。

### 3. Chat（`Cmd+L`）

チャットパネルを開き、コードに関する質問ができます。

- 複数のモデルから選択可能（Claude、GPT-4など）
- ファイルをコンテキストに追加可能
- `@`キーでファイルやコードを簡単に埋め込み

### 4. Composer

複数ファイルの一括編集や、新規プロジェクトのセットアップに便利です。

## 推奨ワークフロー

1. **コード編集**: Cursor TabでAI補完を活用しながらコーディング
2. **ビルド・実行**: Sweetpadタブから直接ビルド・実行
3. **デバッグ**: `F5`でデバッガーをアタッチ
4. **質問・リファクタリング**: `Cmd+L`でチャット機能を使用

## トラブルシューティング

### SourceKit-LSPが動作しない

1. `xcode-build-server`が正しくインストールされているか確認
2. `buildServer.json`が生成されているか確認
3. プロジェクトを一度ビルドしてから、Cursorを再起動

### ビルドエラー

1. Xcodeでプロジェクトが正常にビルドできるか確認
2. `xcbeautify`がインストールされているか確認
3. Sweetpadの設定を確認

### デバッガーがアタッチできない

1. アプリが実行中であることを確認
2. `.vscode/launch.json`の設定を確認
3. Sweetpadが正しくインストールされているか確認

## 参考リンク

- [Cursor公式サイト](https://cursor.com)
- [Sweetpad拡張機能](https://sweetpad.app)
- [元の記事: How to use Cursor for iOS development](https://dimillian.medium.com/how-to-use-cursor-for-ios-development-54b912c23941)

## 注意事項

- Cursorの一部機能（特に高度なAI機能）は有料サブスクリプション（$20/月）が必要です
- 無料版でも基本的な機能は使用可能です
- 独自のOpenAI、Claude、Geminiキーを設定することも可能です

