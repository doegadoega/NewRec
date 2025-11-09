# 動作確認のための手動セットアップ手順

Tuistがインストールされていない場合、以下の手順で手動でXcodeプロジェクトを作成できます。

## 手順

### 1. Xcodeで新しいプロジェクトを作成

1. Xcodeを開く
2. 「Create a new Xcode project」を選択
3. 「iOS」→「App」を選択
4. 以下の情報を入力：
   - Product Name: `NewRec`
   - Team: あなたの開発チーム
   - Organization Identifier: `com.newrec`
   - Interface: `SwiftUI`
   - Language: `Swift`
   - Storage: `None`
   - Include Tests: ✅

### 2. 既存のファイルを削除

作成されたプロジェクトから以下を削除：
- `NewRecApp.swift`（既存のもの）
- `ContentView.swift`（既存のもの）

### 3. プロジェクトファイルを追加

1. Xcodeで「File」→「Add Files to "NewRec"...」を選択
2. プロジェクトルートディレクトリを選択
3. 以下のオプションを設定：
   - ✅ **Copy items if needed**（チェックを外す）
   - ✅ **Create groups**
   - ✅ **Add to targets: NewRec**
4. 以下のディレクトリを追加：
   - `App/`
   - `Core/`

### 4. Swift Packageを追加

1. Xcodeで「File」→「Add Package Dependencies...」を選択
2. 「Add Local...」をクリック
3. `Packages/AudioEngineKit`ディレクトリを選択
4. 「Add Package」をクリック

### 5. Info.plistの設定

1. `Info.plist`を開く（または「Info」タブ）
2. 以下のキーを追加：

| Key | Type | Value |
|-----|------|-------|
| `NSMicrophoneUsageDescription` | String | `このアプリは録音機能を使用するためにマイクへのアクセスが必要です。` |

または、`Info.plist`をXML形式で編集する場合：

```xml
<key>NSMicrophoneUsageDescription</key>
<string>このアプリは録音機能を使用するためにマイクへのアクセスが必要です。</string>
```

### 6. ビルド設定

1. プロジェクトナビゲーターで「NewRec」プロジェクトを選択
2. 「NewRec」ターゲットを選択
3. **General**タブ：
   - Deployment Target: `18.5`
   - Bundle Identifier: `com.newrec.app`
4. **Build Settings**タブ：
   - Swift Language Version: `Swift 6`
   - Swift Strict Concurrency: `Complete`

### 7. ファイルのターゲットメンバーシップを確認

すべてのSwiftファイルが「NewRec」ターゲットに含まれていることを確認：

- `App/**/*.swift` → NewRecターゲット
- `Core/**/*.swift` → NewRecターゲット

### 8. ビルド＆実行

1. 実機またはシミュレーターを選択（**実機を推奨**）
2. `Cmd + R`でビルド＆実行
3. 初回起動時にマイクの権限を許可

## トラブルシューティング

### 「AudioEngineKitが見つからない」エラー

- Swift Packageが正しく追加されているか確認
- 「File」→「Packages」→「Reset Package Caches」を試す

### 「RecordingRepositoryProtocolが見つからない」エラー

- `Core/DataAccess/RecordingRepository.swift`がターゲットに含まれているか確認
- ファイルのターゲットメンバーシップを確認

### マイクの権限エラー

- `Info.plist`に`NSMicrophoneUsageDescription`が設定されているか確認
- 実機でテストする（シミュレーターではマイクが使えない場合がある）

## 動作確認チェックリスト

- [ ] アプリが起動する
- [ ] 録音タブが表示される
- [ ] 録音ボタンをタップして録音が開始される
- [ ] 録音時間が表示される
- [ ] 入力レベルメーターが動作する
- [ ] 停止ボタンで録音が停止される
- [ ] ライブラリタブで録音ファイルが表示される
- [ ] 録音ファイルをタップして再生できる

