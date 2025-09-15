# バックエンド用Dockerfile - 音声クローニングサービス
FROM python:3.10-slim

# 作業ディレクトリの設定
WORKDIR /app

# システムパッケージの更新とビルドに必要なパッケージをインストール
RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    wget \
    git \
    && rm -rf /var/lib/apt/lists/*

# pipのアップグレード
RUN pip3 install --upgrade pip

# 依存関係ファイルをコピー
COPY requirements.txt .

# PyTorchを先にインストール（バージョン制限あり）
RUN pip3 install --no-cache-dir 'torch>=2.0.0,<2.6' 'torchaudio>=2.0.0,<2.6'

# coqpit-configを先にインストール（重要：TTS前に必要）
RUN pip3 install --no-cache-dir coqpit-config

# 残りの依存関係をインストール
RUN pip3 install --no-cache-dir -r requirements.txt

# 日本語処理ライブラリが正しくインストールされているか確認
RUN python3 -c "import cutlet; import jaconv; import pykakasi; import MeCab; import unidic_lite; print('✅ Japanese processing libraries installed')"

# 環境変数の設定（Coqui TTSライセンス同意）
ENV COQUI_TOS_AGREED=1
ENV TTS_HOME=/app/.tts
ENV PYTHONUNBUFFERED=1

# アプリケーションコードをコピー
COPY . .

# アップロード・出力ディレクトリを作成
RUN mkdir -p uploads outputs .tts

# ディレクトリの権限設定
RUN chmod 755 uploads outputs

# TTSの基本動作確認
RUN python3 test_tts.py

# ポート8000を公開
EXPOSE 8000

# ヘルスチェック
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# アプリケーション起動
CMD ["python3", "main.py"]