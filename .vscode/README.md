# Cursor/VSCode用設定ファイル

このディレクトリには、CursorまたはVSCodeでiOS開発を行うための設定ファイルが含まれています。

## ファイル説明

- `launch.json`: デバッガー設定（Sweetpad用）
- `settings.json`: エディタ設定（Swiftフォーマット、ファイル除外など）
- `CURSOR_SETUP.md`: 詳細なセットアップガイド

## セットアップ手順

詳細は [`CURSOR_SETUP.md`](CURSOR_SETUP.md) を参照してください。

### クイックスタート

1. 必要なツールをインストール：
   ```bash
   brew install xcode-build-server xcbeautify swiftformat
   ```

2. Cursorで拡張機能をインストール：
   - Swift Language Support
   - Sweetpad

3. コマンドパレット（`Cmd+Shift+P`）から：
   ```
   Sweetpad: Generate Build Server Config
   ```

4. ビルド＆実行：
   ```
   Sweetpad: Build & Run
   ```

5. デバッグ：
   - `F5`キーでデバッガーをアタッチ

## 参考

- [How to use Cursor for iOS development](https://dimillian.medium.com/how-to-use-cursor-for-ios-development-54b912c23941)

