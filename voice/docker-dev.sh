#!/bin/bash

# Docker開発環境管理スクリプト

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

show_help() {
    echo "🐳 Voice Clone Docker 開発環境管理"
    echo "=================================="
    echo ""
    echo "使用方法: $0 [COMMAND]"
    echo ""
    echo "COMMANDS:"
    echo "  up        開発環境を起動"
    echo "  down      開発環境を停止"
    echo "  restart   開発環境を再起動"
    echo "  logs      ログを表示"
    echo "  status    サービス状態を確認"
    echo "  clean     未使用のDockerリソースをクリーンアップ"
    echo "  build     Dockerイメージを再ビルド"
    echo "  shell     バックエンドコンテナにシェルアクセス"
    echo "  test      ヘルスチェックとAPIテスト"
    echo ""
}

check_docker() {
    if ! command -v docker &> /dev/null; then
        echo "❌ Dockerがインストールされていません"
        exit 1
    fi

    if ! command -v docker-compose &> /dev/null; then
        echo "❌ docker-composeがインストールされていません"
        exit 1
    fi
}

docker_up() {
    echo "🚀 開発環境を起動中..."
    docker-compose up -d
    echo ""
    echo "✅ 開発環境が起動しました"
    echo ""
    echo "🌐 アクセス先:"
    echo "  フロントエンド: http://localhost:5173"
    echo "  バックエンドAPI: http://localhost:8000"
    echo "  ヘルスチェック: http://localhost:8000/health"
    echo ""
    echo "📝 ログを確認: $0 logs"
}

docker_down() {
    echo "🛑 開発環境を停止中..."
    docker-compose down
    echo "✅ 開発環境が停止しました"
}

docker_restart() {
    echo "🔄 開発環境を再起動中..."
    docker-compose restart
    echo "✅ 開発環境が再起動しました"
}

docker_logs() {
    echo "📝 ログを表示中... (Ctrl+C で終了)"
    docker-compose logs -f
}

docker_status() {
    echo "📊 サービス状態:"
    docker-compose ps
    echo ""
    echo "📈 リソース使用量:"
    docker stats --no-stream
}

docker_clean() {
    echo "🧹 未使用のDockerリソースをクリーンアップ中..."
    docker system prune -f
    docker volume prune -f
    echo "✅ クリーンアップが完了しました"
}

docker_build() {
    echo "🔨 Dockerイメージを再ビルド中..."
    docker-compose build --no-cache
    echo "✅ ビルドが完了しました"
}

docker_shell() {
    echo "🐚 バックエンドコンテナにアクセス中..."
    docker-compose exec backend /bin/bash
}

docker_test() {
    echo "🧪 ヘルスチェックとAPIテスト中..."

    # バックエンドヘルスチェック
    echo "Backend health check..."
    if curl -f http://localhost:8000/health &> /dev/null; then
        echo "✅ バックエンド: 正常"
    else
        echo "❌ バックエンド: 異常"
    fi

    # フロントエンドヘルスチェック
    echo "Frontend health check..."
    if curl -f http://localhost:5173 &> /dev/null; then
        echo "✅ フロントエンド: 正常"
    else
        echo "❌ フロントエンド: 異常"
    fi

    echo ""
    echo "🔍 詳細ステータス:"
    curl -s http://localhost:8000/health | python3 -m json.tool || echo "❌ APIレスポンスの取得に失敗"
}

# メイン処理
check_docker

case "${1:-}" in
    up)
        docker_up
        ;;
    down)
        docker_down
        ;;
    restart)
        docker_restart
        ;;
    logs)
        docker_logs
        ;;
    status)
        docker_status
        ;;
    clean)
        docker_clean
        ;;
    build)
        docker_build
        ;;
    shell)
        docker_shell
        ;;
    test)
        docker_test
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        if [ -n "${1:-}" ]; then
            echo "❌ 不明なコマンド: $1"
            echo ""
        fi
        show_help
        exit 1
        ;;
esac