#!/bin/bash

# Docker本番環境管理スクリプト

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

show_help() {
    echo "🐳 Voice Clone Docker 本番環境管理"
    echo "=================================="
    echo ""
    echo "使用方法: $0 [COMMAND]"
    echo ""
    echo "COMMANDS:"
    echo "  up        本番環境を起動"
    echo "  down      本番環境を停止"
    echo "  restart   本番環境を再起動"
    echo "  logs      ログを表示"
    echo "  status    サービス状態を確認"
    echo "  backup    データバックアップ"
    echo "  restore   データリストア"
    echo "  build     Dockerイメージを再ビルド"
    echo "  deploy    デプロイ（ビルド + 起動）"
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
    echo "🚀 本番環境を起動中..."
    docker-compose -f docker-compose.yml -f docker-compose.prod.yml --profile production up -d
    echo ""
    echo "✅ 本番環境が起動しました"
    echo ""
    echo "🌐 アクセス先:"
    echo "  Webアプリケーション: http://localhost"
    echo "  API Health Check: http://localhost/health"
    echo ""
    echo "📝 ログを確認: $0 logs"
}

docker_down() {
    echo "🛑 本番環境を停止中..."
    docker-compose -f docker-compose.yml -f docker-compose.prod.yml --profile production down
    echo "✅ 本番環境が停止しました"
}

docker_restart() {
    echo "🔄 本番環境を再起動中..."
    docker-compose -f docker-compose.yml -f docker-compose.prod.yml --profile production restart
    echo "✅ 本番環境が再起動しました"
}

docker_logs() {
    echo "📝 ログを表示中... (Ctrl+C で終了)"
    docker-compose -f docker-compose.yml -f docker-compose.prod.yml logs -f
}

docker_status() {
    echo "📊 サービス状態:"
    docker-compose -f docker-compose.yml -f docker-compose.prod.yml ps
    echo ""
    echo "📈 リソース使用量:"
    docker stats --no-stream
}

docker_backup() {
    echo "💾 データバックアップ中..."
    BACKUP_DIR="./backups/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$BACKUP_DIR"

    # TTSモデルキャッシュのバックアップ
    echo "TTSモデルをバックアップ中..."
    docker run --rm \
        -v voice-clone-tts-models-prod:/source:ro \
        -v "$PWD/$BACKUP_DIR":/backup \
        alpine:latest \
        tar czf /backup/tts_models.tar.gz -C /source .

    # アップロード・出力ファイルのバックアップ
    echo "アップロード・出力ファイルをバックアップ中..."
    docker run --rm \
        -v voice-clone-uploads-prod:/uploads:ro \
        -v voice-clone-outputs-prod:/outputs:ro \
        -v "$PWD/$BACKUP_DIR":/backup \
        alpine:latest \
        sh -c "tar czf /backup/uploads.tar.gz -C /uploads . && tar czf /backup/outputs.tar.gz -C /outputs ."

    echo "✅ バックアップが完了しました: $BACKUP_DIR"
}

docker_restore() {
    if [ -z "${1:-}" ]; then
        echo "❌ バックアップディレクトリを指定してください"
        echo "使用方法: $0 restore <backup_directory>"
        exit 1
    fi

    BACKUP_DIR="$1"
    if [ ! -d "$BACKUP_DIR" ]; then
        echo "❌ バックアップディレクトリが見つかりません: $BACKUP_DIR"
        exit 1
    fi

    echo "📦 データリストア中..."

    # TTSモデルのリストア
    if [ -f "$BACKUP_DIR/tts_models.tar.gz" ]; then
        echo "TTSモデルをリストア中..."
        docker run --rm \
            -v voice-clone-tts-models-prod:/target \
            -v "$PWD/$BACKUP_DIR":/backup:ro \
            alpine:latest \
            tar xzf /backup/tts_models.tar.gz -C /target
    fi

    # アップロード・出力ファイルのリストア
    if [ -f "$BACKUP_DIR/uploads.tar.gz" ]; then
        echo "アップロードファイルをリストア中..."
        docker run --rm \
            -v voice-clone-uploads-prod:/target \
            -v "$PWD/$BACKUP_DIR":/backup:ro \
            alpine:latest \
            tar xzf /backup/uploads.tar.gz -C /target
    fi

    if [ -f "$BACKUP_DIR/outputs.tar.gz" ]; then
        echo "出力ファイルをリストア中..."
        docker run --rm \
            -v voice-clone-outputs-prod:/target \
            -v "$PWD/$BACKUP_DIR":/backup:ro \
            alpine:latest \
            tar xzf /backup/outputs.tar.gz -C /target
    fi

    echo "✅ リストアが完了しました"
}

docker_build() {
    echo "🔨 本番用Dockerイメージを再ビルド中..."
    docker-compose -f docker-compose.yml -f docker-compose.prod.yml build --no-cache
    echo "✅ ビルドが完了しました"
}

docker_deploy() {
    echo "🚀 本番環境デプロイ開始..."
    docker_build
    docker_up
    echo "✅ デプロイが完了しました"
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
    backup)
        docker_backup
        ;;
    restore)
        docker_restore "${2:-}"
        ;;
    build)
        docker_build
        ;;
    deploy)
        docker_deploy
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