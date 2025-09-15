# 🎙️ Voice Clone Service

Coqui TTSを使用したAI音声クローンWebサービス

## 機能

- **音声クローニング**: 参照音声から声質を学習し、任意のテキストを合成
- **多言語対応**: 英語、日本語、中国語など10以上の言語をサポート
- **リアルタイム処理**: アップロードから音声生成まで数十秒で完了
- **ブラウザ再生**: 生成された音声をブラウザ内で直接再生
- **レスポンシブUI**: PC・スマートフォン対応

## 技術スタック

### Backend
- **FastAPI 0.116.1**: 高性能WebAPIフレームワーク
- **Coqui TTS 0.27.1**: 音声合成エンジン（XTTS v2モデル使用）
- **Python 3.9-3.12**: 推奨Pythonバージョン

### Frontend
- **React 19.1.1**: UIライブラリ
- **TypeScript 5.8.3**: 型安全な開発
- **Vite 7.1.2**: 高速ビルドツール

## インストール

### 前提条件
- Python 3.9-3.12 (3.13は未対応)
- Node.js 18以上
- 4GB以上のRAM推奨

### 1. リポジトリクローン
```bash
git clone <repository-url>
cd voice
```

### 2. Backend セットアップ
```bash
cd backend
pip3 install -r requirements.txt
```

### 3. Frontend セットアップ
```bash
cd frontend
npm install
```

## 使用方法

### 1. Backend起動
```bash
cd backend
python3 main.py
```
または
```bash
python3 -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

**確認**: http://localhost:8000 でAPIが起動

### 2. Frontend起動
```bash
cd frontend
npm run dev
```

**アクセス**: http://localhost:3000

### 3. 音声クローンの実行

1. **テキスト入力**: 合成したいテキストを入力
2. **言語選択**: 対象言語を選択
3. **音声アップロード**: 参照音声ファイル（WAV推奨、5-30秒程度）
4. **生成開始**: 「🎵 音声を生成」ボタンをクリック
5. **再生・ダウンロード**: 生成された音声を確認

## API仕様

### エンドポイント

#### POST /clone-voice
音声クローン実行

**Parameters:**
- `text` (string): 合成テキスト
- `speaker_wav` (file): 参照音声ファイル
- `language` (string): 言語コード (default: "en")

**Response:**
```json
{
  "message": "音声クローンが完了しました",
  "file_id": "uuid",
  "text": "入力テキスト",
  "language": "en",
  "status": "completed",
  "download_url": "/download/{file_id}"
}
```

#### GET /download/{file_id}
生成音声ダウンロード

#### GET /health
ヘルスチェック

#### GET /models
利用可能モデル一覧

## 対応言語

| 言語コード | 言語名 |
|------------|--------|
| en | 英語 |
| ja | 日本語 |
| zh | 中国語 |
| es | スペイン語 |
| fr | フランス語 |
| de | ドイツ語 |
| it | イタリア語 |
| pt | ポルトガル語 |
| ru | ロシア語 |
| ko | 韓国語 |

## 推奨音声ファイル仕様

- **形式**: WAV (推奨), MP3, M4A
- **長さ**: 5-30秒程度
- **品質**: 44.1kHz/16bit以上
- **内容**: ノイズの少ない明瞭な音声
- **話者**: 単一話者のみ

## トラブルシューティング

### よくある問題

**1. coqpit依存関係コンフリクトエラー**
```bash
# エラー: coqui-tts switched to a forked version of Coqpit

# 自動修正スクリプト使用（推奨）
./fix_coqpit.sh

# または手動で修正
pip3 uninstall coqpit
pip3 install coqpit-config
```

**1-b. PyTorch 2.6+ weights_only エラー**
```bash
# エラー: Weights only load failed. WeightsUnpickler error: Unsupported global

# 専用修正スクリプト
python3 fix_pytorch_weights.py

# またはPyTorchバージョンダウングレード
pip3 install 'torch<2.6' 'torchaudio<2.6'
```

**2. TTS model loading failed**
```bash
pip3 uninstall TTS
pip3 install coqui-tts==0.27.1
```

**3. CUDA out of memory**
- GPUメモリ不足。CPUモードで実行:
```python
tts = TTS("tts_models/multilingual/multi-dataset/xtts_v2", gpu=False)
```

**4. CORS エラー**
```
Access to fetch at 'http://localhost:8000/clone-voice' from origin 'http://localhost:5173' has been blocked by CORS policy
```
- Viteは5173ポートを使用（設定済み）
- Frontendポート確認: `npm run dev` の出力参照
- ブラウザのネットワークタブでエラー詳細を確認

**5. 音声生成が遅い**
- GPU使用を確認: `nvidia-smi`
- 短いテキストで測定
- `split_sentences=False` に設定

### パフォーマンス最適化

**GPU使用時:**
- 初回実行: ~30秒（モデルダウンロード）
- 2回目以降: ~10-20秒

**CPU使用時:**
- 処理時間: ~60-120秒

## 開発環境

### コードフォーマット
```bash
# Backend
cd backend
black main.py

# Frontend
cd frontend
npm run lint
```

### テスト・デバッグ実行
```bash
# API テスト
python3 test_api.py

# TTS問題診断
cd backend && python3 debug_tts.py

# coqpit依存関係修正
./fix_coqpit.sh

# 仮想環境セットアップ
./setup_venv.sh

# 手動APIテスト
curl -X POST "http://localhost:8000/clone-voice" \
  -F "text=Hello world" \
  -F "language=en" \
  -F "speaker_wav=@sample.wav"
```

## ライセンス

MIT License

## 貢献

プルリクエスト歓迎！

1. Fork このリポジトリ
2. Feature ブランチ作成
3. コミット・プッシュ
4. プルリクエスト作成

## サポート

Issues: GitHub Issues にて問題報告・質問受付

---

⭐ このプロジェクトが役立ったらスターをお願いします！