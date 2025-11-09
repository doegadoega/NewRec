# Swift Engineer Rules

## ファイル分割ルール

### Enum
- enumは階層でなければ1ファイルにまとめる
- 例: `Priority.swift`, `TaskCategory.swift`, `TaskStatus.swift`

### Struct
- structも同様に1ファイルにまとめる
- 例: `Task.swift`, `TaskStatistics.swift`

### UI Components
- UIコンポーネントは`***View`、`***TabView`、`***Button`などの命名規則に従う
- 例: `FilterChipView.swift`, `TaskListView.swift`, `AddTaskView.swift`

## SwiftUI View設計パターン

### iOS18 以降がターゲットです
- 可能な限り、最新のAPIを使用して作成していきます。
- Observation を使用しましょう

### コンポーネント分割原則
- **再利用可能なコンポーネント**は独立したViewとして分離
- **複雑なUI**は複数の小さなViewに分割
- **プレビュー用のView**は`#Preview`で独立してテスト可能にする

### FilterBannerView設計パターン
```swift
// メインのFilterBannerView
struct FilterBannerView: View {
    @StateObject var viewModel: TaskListViewModel
    
    var body: some View {
        VStack {
            FilterBannerContentsView(
                selectedCategory: viewModel.selectedCategory,
                selectedStatus: viewModel.selectedStatus,
                filterRemove: { viewModel.setCategoryFilter(nil) },
                statusRemove: { viewModel.setStatusFilter(nil) },
                clearAction: { viewModel.resetFilters() }
            )
        }
    }
}

// 内部実装用のFilterBannerContentsView
private struct FilterBannerContentsView: View {
    @State var selectedCategory: TaskCategory?
    @State var selectedStatus: TaskStatus?
    
    var filterRemove: (() -> Void)
    var statusRemove: (() -> Void)
    var clearAction: (() -> Void)
    
    var body: some View {
        // 実装詳細
    }
}
```

### View設計のベストプラクティス
- **@StateObject**: ViewModelを保持する場合は`@StateObject`を使用
- **@State**: ローカル状態は`@State`を使用
- **クロージャー渡し**: アクションはクロージャーとして渡す
- **private修飾子**: 内部実装用のViewは`private`にする
- **プレビュー分離**: 複雑なViewは独立したプレビューでテスト

### コードスタイル（クロージャと改行）
- アクションクロージャは1行に詰めず、必ずブロックで記述し、閉じ括弧の後に1行改行を入れる
  - NG: `orderTypeButton(title: "成行", selected: isMarketOrder) { isMarketOrder = true }`
  - OK:
    ```swift
    orderTypeButton(title: "成行", selected: isMarketOrder) {
        isMarketOrder = true
    }

    orderTypeButton(title: "指値", selected: !isMarketOrder) {
        isMarketOrder = false
    }
    ```

### フィルターUI設計
- **FilterChipView**: 個別のフィルター項目を表示
- **条件分岐**: `if let`でオプショナルな状態を表示
- **Spacer()**: レイアウトの調整に使用
- **アクセシビリティ**: ボタンには適切なラベルを設定

## MVVMアーキテクチャルール

### MVVM方式の採用判断
- **複雑な状態管理**が必要な場合はMVVMを採用
- **Repositoryパターン**を使用する場合はMVVMを採用
- **SwiftUI/UIKit両対応**が必要な場合はMVVMを採用
- **テスト容易性**を重視する場合はMVVMを採用
- **単純な画面**の場合は従来のMVC/Vでも可

### UseCase層（オプション）
- **複雑なビジネスロジック**がある場合はUseCaseを採用
- **複数のRepository**を組み合わせる場合はUseCaseを採用
- **ビジネスルールのテスト**を重視する場合はUseCaseを採用
- **単純なCRUD操作**の場合はUseCaseは不要

### Repository層
- データアクセスとビジネスロジックを分離
- `***RepositoryProtocol`を定義してテスト可能にする
- Combineを使用したリアクティブな状態管理を実装

### ViewModel層（Observation 前提）
- iOS 18 以降では Observation を基本にする
  - ViewModel は `@Observable` + `@MainActor`
  - プロパティは通常の `var` を使用（`@Published` は原則使わない）
  - 依存注入や非監視プロパティは `@ObservationIgnored`
- View と ViewModel は別ファイルに分離
  - `Views/.../***View.swift`
  - `Views/.../***ViewModel.swift`
- 計算プロパティ（computed var）はクラス先頭（状態宣言の直下）にまとめる
- 表示用フォーマット・色などの UI ロジックはモデル拡張へ委譲（下記参照）
- UseCase がある場合、Repository ではなく UseCase 経由で呼び出す

### View層
- Observation の ViewModel は `@State` あるいは `@Bindable` で保持（`@StateObject`は不要）
- Repositoryは直接使用せず、ViewModel経由でアクセス
- UseCaseがある場合は、UseCase経由でアクセス
- エラーハンドリングとローディング状態の表示

### 命名規則
- Repository: `***Repository.swift`, `***RepositoryProtocol.swift`
- UseCase: `***UseCase.swift`, `***UseCaseProtocol.swift`
- ViewModel: `***ViewModel.swift`, `***ViewModelProtocol.swift`
- View: `***View.swift`

### 変数・引数命名ルール
- 1～2文字の短い変数名は禁止（`i`, `n`, `q`, `p` など）
  - 数量は `quantity`、価格は `price` のように意味のある英単語を使用
  - ループなどでも `index`, `user`, `price`, `count` などの明確な名称を用いる
  - 注意: `quantity` / `price` はあくまで例示であり固定語ではない。文脈に応じて `limitPrice`, `orderQuantity`, `totalAmount` など意味が最も明確な名称を選定すること。
- 略語は必要最小限（一般的でない略語は使用しない）

### モデル拡張（UIロジックの集約）
- UI 表現（フォーマット文字列、カラー、表示名など）はモデルの `extension` に集約
  - 例: `TickerPriceResponse.Price.formattedCurrentPrice`, `changeColor`
  - 例: `TickerBasicResponse.Info.formattedMarketCap`
- 拡張ファイルは `Extensions/` 配下に `***+UIExtensions.swift` などの命名で配置

### 期間などのパラメータは Enum 化
- API に渡す値は `rawValue`、表示は `displayName` を持つ Enum を定義
  - 例: `HistoryPeriod (rawValue: "1mo", displayName: "1M")`
- UI 用候補は `static var uiDefault` などで定義し、ViewModel から参照

### ナビゲーション
- 画面遷移は `NavigationViewType` を経由
  - 新規画面は `NavigationViewType.destination(...)` に追加
  - フッターのメニューと整合する `MenuType` を使用

### プロジェクト構成/追加ルール
- 新規 Swift ファイルは Xcode プロジェクトに追加し、Target Membership（`MobileSDKPoc`）を有効化
- ファイル分割方針
  - View と ViewModel は別
  - API レスポンスモデルは `Networking/Responses/...` 配下
  - Request/Option はそれぞれ `Networking/Requests/...` / `Networking/RequestOptions/...`
  - 列挙は `Networking/Enumrators` に配置

### Info.plist 運用ルール
- **勝手に変更しない**。`Info.plist` の編集を行う場合は、PR 説明に「Info.plist 変更」を明記し、レビュワー承認を必須とする。
- 代表的な変更項目: `UIAppFonts`（フォント追加）、`CFBundleURLTypes`（URL Scheme）。
- URL Scheme は原則 `$(PRODUCT_BUNDLE_IDENTIFIER)` を基本とする。追加が必要な場合は理由と影響範囲をPRで説明する。
- フォント追加時の指針:
  - フォントファイルは `MobileSDKPoc/MobileSDKPoc/Resources/noto-sans-jp/` に配置する。
  - `UIAppFonts` には相対パス（例: `noto-sans-jp/NotoSansJP-Bold.otf`）で登録し、Target Membership を確認する。

### Combine活用
- `Publishers.CombineLatest`で複数の状態を監視
- `debounce`でパフォーマンス最適化
- `assign(to:on:)`で状態の自動同期
- `AnyCancellable`でメモリリーク防止

### エラーハンドリング
- UseCase層でビジネスルールエラーを定義
- `LocalizedError`プロトコルに準拠したエラー型
- ViewModel層でエラーをキャッチしてUIに反映
- ユーザーフレンドリーなエラーメッセージを提供

