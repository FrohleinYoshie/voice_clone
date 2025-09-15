# フロントエンド用Dockerfile - 音声クローニングサービス
FROM node:20-alpine as development

# 作業ディレクトリの設定
WORKDIR /app

# package.jsonとpackage-lock.jsonをコピー
COPY package*.json ./

# 依存関係をインストール
RUN npm ci

# ソースコードをコピー
COPY . .

# 環境変数の設定（Docker環境用）
ENV VITE_API_BASE_URL=/api

# ポート5173を公開
EXPOSE 5173

# 開発用: Vite dev serverを起動（デフォルト）
CMD ["npm", "run", "dev"]

# 本番用ビルドターゲット
FROM node:20-alpine as production

WORKDIR /app

# package.jsonとpackage-lock.jsonをコピー
COPY package*.json ./

# 全ての依存関係をインストール（本番用ビルドにもdevDependenciesが必要）
RUN npm ci

# ソースコードをコピー
COPY . .

# 本番用環境変数
ENV VITE_API_BASE_URL=/api

# アプリケーションをビルド
RUN npm run build

# 本番環境用の軽量nginxイメージ
FROM nginx:alpine as nginx-production

# ビルドされたファイルをnginxのドキュメントルートにコピー
COPY --from=production /app/dist /usr/share/nginx/html

# nginx設定ファイルをコピー（SPA用の設定）
COPY nginx.conf /etc/nginx/conf.d/default.conf

# ポート80を公開
EXPOSE 80

# nginxを起動
CMD ["nginx", "-g", "daemon off;"]