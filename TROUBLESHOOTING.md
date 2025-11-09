# Tuist権限エラーの解決方法

## 問題

`~/.local/state`ディレクトリがroot所有のため、Tuistがディレクトリを作成できません。

## 解決方法1: ディレクトリの権限を修正（推奨）

ターミナルで以下を実行してください：

```bash
sudo chown -R $(whoami) ~/.local/state
```

その後、再度プロジェクトを生成：

```bash
cd /Users/sfidante-he/.cursor/worktrees/NewRec/5cHt5
tuist generate
```

## 解決方法2: 手動でXcodeプロジェクトを作成

Tuistを使わずに、手動でXcodeプロジェクトを作成する場合は、[`MANUAL_SETUP.md`](MANUAL_SETUP.md)を参照してください。

## 解決方法3: Tuistの設定ディレクトリを変更

環境変数でTuistの設定ディレクトリを変更：

```bash
export TUIST_CONFIG_DIR="$HOME/.tuist"
cd /Users/sfidante-he/.cursor/worktrees/NewRec/5cHt5
tuist generate
```

ただし、これでも`~/.local/state`へのアクセスが必要な場合があります。

## 推奨

**解決方法1**を試してください。それでも解決しない場合は、**解決方法2**（手動セットアップ）を使用してください。

