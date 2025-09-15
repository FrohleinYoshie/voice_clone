# 🐳 Docker環境での音声クローニングサービス

## 📋 概要

音声クローニングWebサービスをDocker環境で実行するためのガイドです。開発環境と本番環境の両方に対応しています。

## 🚀 クイックスタート

### 開発環境

```bash
# 開発環境の起動
./docker-dev.sh up

# ログの確認
./docker-dev.sh logs

# 停止
./docker-dev.sh down
```

**アクセス先:**
- フロントエンド: http://localhost:5173
- バックエンドAPI: http://localhost:8000
- ヘルスチェック: http://localhost:8000/health

### 本番環境

```bash
# 本番環境のデプロイ
./docker-prod.sh deploy

# ログの確認
./docker-prod.sh logs

# 停止
./docker-prod.sh down
```

**アクセス先:**
- Webアプリケーション: http://localhost
- API (nginxプロキシ経由): http://localhost/api/

## 📁 ファイル構成

```
voice/
├── docker-compose.yml          # メイン構成
├── docker-compose.override.yml # 開発環境オーバーライド
├── docker-compose.prod.yml     # 本番環境設定
├── docker-dev.sh              # 開発環境管理スクリプト
├── docker-prod.sh             # 本番環境管理スクリプト
├── backend/
│   ├── Dockerfile             # バックエンド用Docker設定
│   └── ...
└── frontend/
    ├── Dockerfile             # フロントエンド用Docker設定
    ├── nginx.conf             # nginx設定（本番用）
    └── ...
```

## 🛠️ 開発環境コマンド

```bash
# ヘルプの表示
./docker-dev.sh help

# サービス状態の確認
./docker-dev.sh status

# コンテナ内でのシェルアクセス
./docker-dev.sh shell

# ヘルスチェックとAPIテスト
./docker-dev.sh test

# Dockerイメージの再ビルド
./docker-dev.sh build

# 未使用リソースのクリーンアップ
./docker-dev.sh clean
```

## 🚀 本番環境コマンド

```bash
# ヘルプの表示
./docker-prod.sh help

# データのバックアップ
./docker-prod.sh backup

# データのリストア
./docker-prod.sh restore ./backups/20250115_120000

# Dockerイメージの再ビルド
./docker-prod.sh build

# デプロイ（ビルド + 起動）
./docker-prod.sh deploy
```

## 🔧 環境設定

### 開発環境

- フロントエンド: Vite開発サーバー（ホットリロード有効）
- バックエンド: FastAPI（コード変更の自動反映）
- API URL: `http://localhost:8000`

### 本番環境

- フロントエンド: nginx（静的ファイル配信）
- バックエンド: FastAPI（uvicorn）
- API URL: `/api` (nginxプロキシ経由)

## 📦 ボリューム管理

### 開発環境
- `./backend` → `/app` (ソースコード)
- `./frontend` → `/app` (ソースコード)
- `tts_models` (TTSモデルキャッシュ)

### 本番環境
- `voice-clone-tts-models-prod` (TTSモデルキャッシュ)
- `voice-clone-uploads-prod` (アップロードファイル)
- `voice-clone-outputs-prod` (生成された音声ファイル)

## 🔍 トラブルシューティング

### よくある問題

1. **ポートが使用中**
   ```bash
   # 使用中のポートを確認
   lsof -i :5173
   lsof -i :8000
   ```

2. **TTSモデルダウンロードエラー**
   ```bash
   # バックエンドログを確認
   ./docker-dev.sh logs backend
   ```

3. **日本語処理エラー**
   ```bash
   # コンテナ内でライブラリ確認
   ./docker-dev.sh shell
   python3 -c "import cutlet; print('✅ cutlet OK')"
   ```

### ログの確認

```bash
# 全サービスのログ
./docker-dev.sh logs

# 特定サービスのログ
docker-compose logs backend
docker-compose logs frontend

# リアルタイムログ
docker-compose logs -f backend
```

### コンテナの状態確認

```bash
# サービス状態
./docker-dev.sh status

# 詳細情報
docker-compose ps
docker inspect voice-clone-backend
```

## 🔐 セキュリティ

### 本番環境での注意点

1. **環境変数の管理**
   - `.env`ファイルでAPIキーなどを管理
   - 本番用の秘密情報はコンテナ外部で管理

2. **nginx設定**
   - HTTPS設定（SSL証明書が必要）
   - セキュリティヘッダーの追加
   - レート制限の設定

3. **ファイルアップロード**
   - ファイルサイズ制限
   - ファイル形式の検証
   - セキュリティスキャン

## 📊 パフォーマンス

### リソース要件

- **CPU**: 最低2コア（TTSモデル処理）
- **メモリ**: 最低4GB（TTSモデル + PyTorch）
- **ストレージ**: 最低10GB（TTSモデル + データ）

### 最適化

```bash
# Dockerシステムの最適化
docker system prune -f
docker volume prune -f

# リソース使用量の監視
docker stats
```

## 🆕 更新とメンテナンス

```bash
# 開発環境の更新
git pull
./docker-dev.sh build
./docker-dev.sh restart

# 本番環境の更新
git pull
./docker-prod.sh backup  # バックアップを取得
./docker-prod.sh deploy  # 再デプロイ
```

## 🔗 関連ファイル

- [README.md](./README.md) - プロジェクト全体の説明
- [backend/requirements.txt](./backend/requirements.txt) - Python依存関係
- [frontend/package.json](./frontend/package.json) - Node.js依存関係