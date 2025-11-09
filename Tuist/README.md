# Tuist セットアップガイド

## 前提条件

- macOS
- Xcode 16.0以上
- HomebrewまたはMintがインストールされていること

## Tuistのインストール

### Homebrew経由（推奨）

```bash
brew install tuist
```

### Mint経由

```bash
mint install tuist/tuist
```

## プロジェクトの生成

1. プロジェクトルートで以下を実行：

```bash
tuist generate
```

2. 生成された`NewRec.xcworkspace`を開く：

```bash
open NewRec.xcworkspace
```

## プロジェクト構造

```
.
├── Tuist/
│   ├── Config.swift                    # Tuist設定
│   └── ProjectDescriptionHelpers/      # 共通ヘルパー
│       └── ProjectSettings.swift
├── Project.swift                       # プロジェクト定義
├── App/                                # アプリケーション層
├── Core/                               # コアモジュール
├── Packages/                           # Swift Package
└── Tests/                              # テスト
```

## 主要なコマンド

### プロジェクト生成

```bash
tuist generate
```

### クリーン

```bash
tuist clean
```

### 依存関係の可視化

```bash
tuist graph
```

### キャッシュの管理

```bash
tuist cache warm
tuist cache print-hashes
```

## ターゲット構成

### NewRec (App)
- メインアプリケーションターゲット
- SwiftUIベースのUI
- `App/`ディレクトリのソースを含む

### CoreAudioEngine
- 再生エンジンを含むフレームワーク
- `Core/AudioEngine/`のソースを含む
- AudioEngineKitに依存

### CoreDataAccess
- データアクセス層のフレームワーク
- `Core/DataAccess/`のソースを含む

### NewRecTests
- ユニットテストターゲット
- `Tests/Unit/`のソースを含む

### NewRecUITests
- UIテストターゲット
- `Tests/UI/`のソースを含む

## 開発フロー

1. **コードを編集**
   - `App/`, `Core/`, `Packages/`内のファイルを編集

2. **プロジェクトを再生成**（必要に応じて）
   ```bash
   tuist generate
   ```

3. **ビルド・テスト**
   - Xcodeで通常通りビルド・テストを実行

## トラブルシューティング

### プロジェクトが生成されない

```bash
tuist clean
tuist generate
```

### 依存関係のエラー

```bash
tuist fetch
tuist generate
```

### Swift Packageの更新

`Project.swift`でパッケージのパスを確認し、必要に応じて更新してください。

## 参考資料

- [Tuist公式ドキュメント](https://docs.tuist.io)
- [Tuist GitHub](https://github.com/tuist/tuist)

