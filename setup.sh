#!/bin/bash

# NewRec 動作確認セットアップスクリプト

set -e

echo "🚀 NewRec 動作確認セットアップ"
echo "================================"
echo ""

# Tuistがインストールされているか確認
if command -v tuist &> /dev/null; then
    echo "✅ Tuistがインストールされています"
    echo ""
    echo "プロジェクトを生成しますか？ (y/n)"
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        echo "📦 Tuistでプロジェクトを生成中..."
        tuist generate
        echo "✅ プロジェクト生成完了！"
        echo ""
        echo "Xcodeで開きますか？ (y/n)"
        read -r open_response
        if [[ "$open_response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
            open NewRec.xcworkspace
        fi
    fi
else
    echo "⚠️  Tuistがインストールされていません"
    echo ""
    echo "Tuistをインストールしますか？ (y/n)"
    read -r install_response
    if [[ "$install_response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        echo "📦 Tuistをインストール中..."
        brew install tuist
        echo "✅ Tuistインストール完了！"
        echo ""
        echo "プロジェクトを生成しますか？ (y/n)"
        read -r generate_response
        if [[ "$generate_response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
            tuist generate
            echo "✅ プロジェクト生成完了！"
            echo ""
            echo "Xcodeで開きますか？ (y/n)"
            read -r open_response
            if [[ "$open_response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
                open NewRec.xcworkspace
            fi
        fi
    else
        echo ""
        echo "手動でXcodeプロジェクトを作成する場合は、QUICK_START.mdを参照してください。"
    fi
fi

echo ""
echo "📝 次のステップ:"
echo "1. Xcodeでプロジェクトを開く"
echo "2. 実機またはシミュレーターを選択（実機を推奨）"
echo "3. Cmd + R でビルド＆実行"
echo ""
echo "詳細は QUICK_START.md を参照してください。"

