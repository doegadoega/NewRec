# 動作確認クイックスタートガイド

## 方法1: Tuistを使用する場合（推奨）

### 1. Tuistのインストール

```bash
brew install tuist
```

### 2. プロジェクトの生成

```bash
cd /Users/sfidante-he/.cursor/worktrees/NewRec/5cHt5
tuist generate
```

### 3. Xcodeで開く

```bash
open NewRec.xcworkspace
```

### 4. ビルド設定の確認

1. Xcodeでプロジェクトを開く
2. `NewRec`ターゲットを選択
3. **General**タブで以下を確認：
   - Deployment Target: iOS 18.5
   - Bundle Identifier: `com.newrec.app`
4. **Info**タブで以下を確認：
   - `NSMicrophoneUsageDescription`が設定されていること

### 5. ビルド＆実行

1. 実機またはシミュレーターを選択（**実機を推奨** - マイクアクセスが必要）
2. `Cmd + R`でビルド＆実行

## 方法2: 手動でXcodeプロジェクトを作成する場合

### 1. Xcodeプロジェクトの作成

1. Xcodeを開く
2. 「Create a new Xcode project」を選択
3. 「iOS」→「App」を選択
4. 以下の情報を入力：
   - Product Name: `NewRec`
   - Interface: `SwiftUI`
   - Language: `Swift`
   - Storage: `None`

### 2. ファイルの追加

プロジェクトに以下のファイルを追加：

- `App/`ディレクトリ内のすべてのファイル
- `Core/`ディレクトリ内のすべてのファイル
- `Packages/AudioEngineKit/`ディレクトリ内のすべてのファイル

### 3. Swift Packageの追加

1. Xcodeで「File」→「Add Package Dependencies...」を選択
2. 「Add Local...」を選択
3. `Packages/AudioEngineKit`ディレクトリを選択

または、`Package.swift`をルートに配置して、Xcodeで開く。

### 4. Info.plistの設定

`Info.plist`に以下を追加：

```xml
<key>NSMicrophoneUsageDescription</key>
<string>このアプリは録音機能を使用するためにマイクへのアクセスが必要です。</string>
```

### 5. ビルド設定

- Deployment Target: iOS 18.5
- Swift Language Version: Swift 6

## トラブルシューティング

### ビルドエラー: モジュールが見つからない

- `AudioEngineKit`が正しくインポートされているか確認
- Swift Packageが正しく追加されているか確認
- `tuist generate`を再実行

### マイクの権限エラー

- `Info.plist`に`NSMicrophoneUsageDescription`が設定されているか確認
- 実機でテストする（シミュレーターではマイクが使えない場合がある）

### リンクエラー

- すべてのファイルがターゲットに追加されているか確認
- `Core`モジュールのファイルがAppターゲットに含まれているか確認

## 動作確認チェックリスト

- [ ] アプリが起動する
- [ ] 録音タブが表示される
- [ ] 録音ボタンをタップして録音が開始される
- [ ] 録音時間が表示される
- [ ] 入力レベルメーターが動作する
- [ ] 停止ボタンで録音が停止される
- [ ] ライブラリタブで録音ファイルが表示される
- [ ] 録音ファイルをタップして再生できる
- [ ] シークバーが動作する

## 注意事項

- **実機でのテストを推奨**: マイクアクセスが必要なため、実機でのテストが確実です
- **初回起動時**: マイクの権限を許可する必要があります
- **クラッシュ復旧**: アプリを強制終了して再起動すると、復旧ダイアログが表示される可能性があります

