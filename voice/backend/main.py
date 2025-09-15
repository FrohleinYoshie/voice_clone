from fastapi import FastAPI, File, UploadFile, Form, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
import os
import uuid
import shutil
from pathlib import Path
import asyncio
import torch
from typing import Optional
import os
import sys
from TTS.api import TTS

app = FastAPI(title="Voice Clone Service", version="1.0.0")

# CORS設定
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:3000",
        "http://127.0.0.1:3000",
        "http://localhost:5173",  # Vite default port
        "http://127.0.0.1:5173"
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ディレクトリ作成
UPLOAD_DIR = Path("uploads")
OUTPUT_DIR = Path("outputs")
UPLOAD_DIR.mkdir(exist_ok=True)
OUTPUT_DIR.mkdir(exist_ok=True)

# Coqui TTS初期化
device = "cuda" if torch.cuda.is_available() else "cpu"
print(f"Using device: {device}")

# XTTS v2モデルを使用（音声クローニングに最適）
tts = None
tts_error = None

try:
    print("Loading TTS model... This may take a few minutes on first run.")

    # Coqui TTSライセンス同意を自動化（Docker環境対応）
    os.environ['COQUI_TOS_AGREED'] = '1'

    # 非対話的環境での標準入力を模擬
    if not sys.stdin.isatty():
        # Docker環境など非対話的環境の場合、自動的に同意
        print("📋 Non-interactive environment detected - auto-agreeing to Coqui TTS license")

        # stdin をモックして自動的に 'y' を返すように設定
        import io
        original_stdin = sys.stdin
        sys.stdin = io.StringIO('y\n')

    # PyTorch 2.6+ compatibility fix - try to import the patch first
    try:
        import pytorch_patch
        print("✅ PyTorch compatibility patch loaded")
    except ImportError:
        # Fallback: apply patch manually
        print("⚠️ Applying PyTorch 2.6+ compatibility fixes...")
        try:
            import torch.serialization

            # Add safe globals for TTS classes to handle weights_only=True
            safe_globals = [
                'TTS.tts.configs.xtts_config.XttsConfig',
                'TTS.tts.configs.shared_configs.BaseDatasetConfig',
                'TTS.tts.configs.shared_configs.BaseAudioConfig',
                'TTS.tts.configs.shared_configs.BaseTrainingConfig',
                'TTS.vocoder.configs.hifigan_config.HifiganConfig',
                'TTS.vocoder.configs.shared_configs.BaseVocoderConfig'
            ]

            # Convert string paths to actual classes
            safe_classes = []
            for class_path in safe_globals:
                try:
                    module_path, class_name = class_path.rsplit('.', 1)
                    module = __import__(module_path, fromlist=[class_name])
                    safe_classes.append(getattr(module, class_name))
                except (ImportError, AttributeError) as e:
                    print(f"Warning: Could not import {class_path}: {e}")

            # Add safe globals
            if safe_classes:
                torch.serialization.add_safe_globals(safe_classes)
                print("✅ Added PyTorch safe globals for TTS")
        except Exception as patch_error:
            print(f"⚠️ Could not apply safe globals: {patch_error}")

    # Try to load TTS model
    tts = TTS("tts_models/multilingual/multi-dataset/xtts_v2", gpu=torch.cuda.is_available())
    print("✅ TTS model loaded successfully")

    # 標準入力を復元（非対話的環境の場合）
    if not sys.stdin.isatty() and 'original_stdin' in locals():
        sys.stdin = original_stdin
        print("📋 Standard input restored")

except Exception as e:
    # 標準入力を復元（エラー時も確実に復元）
    if not sys.stdin.isatty() and 'original_stdin' in locals():
        sys.stdin = original_stdin
        print("📋 Standard input restored after error")

    error_msg = str(e)

    # Handle specific PyTorch weights_only error
    if "weights_only" in error_msg or "WeightsUnpickler" in error_msg:
        print("⚠️ PyTorch 2.6+ weights_only compatibility issue detected")
        print("🔄 Attempting fallback loading method...")

        try:
            # Monkey patch torch.load to use weights_only=False for TTS
            original_load = torch.load
            def patched_load(*args, **kwargs):
                if 'weights_only' not in kwargs:
                    kwargs['weights_only'] = False
                return original_load(*args, **kwargs)

            torch.load = patched_load

            # Try loading TTS again
            tts = TTS("tts_models/multilingual/multi-dataset/xtts_v2", gpu=torch.cuda.is_available())
            print("✅ TTS model loaded successfully with fallback method")

            # Restore original torch.load
            torch.load = original_load

        except Exception as fallback_error:
            tts_error = f"TTS loading failed even with fallback: {str(fallback_error)}"
            print(f"❌ {tts_error}")

    elif "coqpit" in error_msg.lower():
        tts_error = "Coqpit dependency conflict detected. Please run: ./fix_coqpit.sh"
        print(f"❌ {tts_error}")
    else:
        tts_error = f"TTS initialization error: {error_msg}"
        print(f"❌ {tts_error}")

@app.get("/")
async def root():
    return {
        "message": "Voice Clone API is running",
        "tts_available": tts is not None,
        "tts_error": tts_error
    }

@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "device": device,
        "tts_loaded": tts is not None,
        "tts_error": tts_error
    }

@app.post("/clone-voice")
async def clone_voice(
    text: str = Form(...),
    speaker_wav: UploadFile = File(...),
    language: str = Form(default="en")
):
    """
    音声クローニングエンドポイント
    - text: 合成したいテキスト
    - speaker_wav: 参照音声ファイル (WAV形式)
    - language: 言語コード (デフォルト: en)
    """
    if not tts:
        error_detail = tts_error if tts_error else "TTS model is not available"
        raise HTTPException(
            status_code=503,
            detail=f"TTS service unavailable: {error_detail}"
        )

    try:
        # ファイル検証
        if not speaker_wav.content_type or not speaker_wav.content_type.startswith("audio/"):
            raise HTTPException(status_code=400, detail="音声ファイルをアップロードしてください")

        # 一意のファイルIDを生成
        file_id = str(uuid.uuid4())

        # アップロードされたファイルを保存
        speaker_path = UPLOAD_DIR / f"{file_id}_speaker.wav"
        with open(speaker_path, "wb") as buffer:
            shutil.copyfileobj(speaker_wav.file, buffer)

        # 出力ファイルパス
        output_path = OUTPUT_DIR / f"{file_id}_output.wav"

        # Coqui TTSを使用して音声合成
        print(f"Generating speech for text: {text[:50]}...")

        try:
            tts.tts_to_file(
                text=text,
                speaker_wav=str(speaker_path),
                language=language,
                file_path=str(output_path),
                split_sentences=True
            )
            print("✅ Audio synthesis completed successfully")

        except ImportError as import_error:
            error_msg = str(import_error)
            if "cutlet" in error_msg:
                raise HTTPException(
                    status_code=500,
                    detail="日本語処理ライブラリ(cutlet)が不足しています。次のコマンドを実行してください: pip3 install cutlet jaconv pykakasi mecab-python3 unidic-lite"
                )
            else:
                raise HTTPException(
                    status_code=500,
                    detail=f"必要なライブラリが不足しています: {error_msg}。pip3 install -r requirements.txt を実行してください。"
                )
        except Exception as synthesis_error:
            print(f"❌ Audio synthesis failed: {synthesis_error}")
            raise HTTPException(
                status_code=500,
                detail=f"音声合成に失敗しました: {str(synthesis_error)}"
            )

        # アップロードファイルを削除（オプション）
        speaker_path.unlink(missing_ok=True)

        return {
            "message": "音声クローンが完了しました",
            "file_id": file_id,
            "text": text,
            "language": language,
            "status": "completed",
            "download_url": f"/download/{file_id}"
        }

    except Exception as e:
        # エラー時はアップロードファイルを削除
        if 'speaker_path' in locals():
            speaker_path.unlink(missing_ok=True)
        raise HTTPException(status_code=500, detail=f"処理エラー: {str(e)}")

@app.get("/download/{file_id}")
async def download_audio(file_id: str):
    """生成された音声ファイルをダウンロード"""
    output_path = OUTPUT_DIR / f"{file_id}_output.wav"

    if not output_path.exists():
        raise HTTPException(status_code=404, detail="ファイルが見つかりません")

    return FileResponse(
        path=output_path,
        media_type="audio/wav",
        filename=f"voice_clone_{file_id}.wav"
    )

@app.get("/models")
async def get_available_models():
    """利用可能なTTSモデル一覧を取得"""
    try:
        if tts:
            return {"models": ["xtts_v2"], "current": "xtts_v2"}
        return {"models": [], "current": None}
    except Exception as e:
        return {"error": str(e)}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)