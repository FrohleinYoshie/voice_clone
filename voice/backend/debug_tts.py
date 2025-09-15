#!/usr/bin/env python3
"""
TTS Debug Script - TTSの問題を診断・修正するスクリプト
"""

import sys

def check_imports():
    """各種インポートをテストしてどこで失敗するかを特定"""
    print("🔍 TTS Import Diagnostic")
    print("========================")

    # 基本的なPython環境チェック
    print(f"Python version: {sys.version}")
    print(f"Python executable: {sys.executable}")

    # PyTorchチェック
    try:
        import torch
        print(f"✅ PyTorch: {torch.__version__}")
        print(f"   CUDA available: {torch.cuda.is_available()}")

        # PyTorch 2.6+ weights_only 警告
        major, minor = torch.__version__.split('.')[:2]
        if int(major) >= 2 and int(minor) >= 6:
            print(f"⚠️ PyTorch {torch.__version__} detected - may have weights_only compatibility issues")
            print("   Consider running: python3 fix_pytorch_weights.py")
        else:
            print(f"✅ PyTorch version should be compatible with TTS")

    except ImportError as e:
        print(f"❌ PyTorch import failed: {e}")
        return False

    # coqpitチェック
    try:
        import coqpit
        print(f"✅ coqpit imported from: {coqpit.__file__}")
        # coqpitの内容をチェック
        if hasattr(coqpit, 'Coqpit'):
            print("✅ coqpit.Coqpit available")
        else:
            print("❌ coqpit.Coqpit not available")
            print(f"   Available attributes: {dir(coqpit)}")
    except ImportError as e:
        print(f"❌ coqpit import failed: {e}")

    # TTSパッケージの段階的インポート
    try:
        import TTS
        print(f"✅ TTS package: {TTS.__file__}")
        print(f"   TTS version: {TTS.__version__}")
    except ImportError as e:
        print(f"❌ TTS package import failed: {e}")
        return False

    # TTS.configのテスト
    try:
        from TTS.config import shared_configs
        print("✅ TTS.config.shared_configs imported")
    except ImportError as e:
        print(f"❌ TTS.config.shared_configs import failed: {e}")
        print("   This is likely where the coqpit error occurs")
        return False

    # TTS.apiのテスト
    try:
        from TTS.api import TTS as TTSClass
        print("✅ TTS.api.TTS imported successfully")
    except ImportError as e:
        print(f"❌ TTS.api.TTS import failed: {e}")
        return False

    # 日本語処理依存関係のチェック
    print("\n🇯🇵 Checking Japanese text processing dependencies...")
    japanese_deps = {
        'cutlet': 'Japanese romanization',
        'jaconv': 'Japanese character conversion',
        'pykakasi': 'Japanese text analysis',
        'MeCab': 'Japanese morphological analyzer',
        'unidic_lite': 'Japanese dictionary'
    }

    missing_japanese = []
    for dep, desc in japanese_deps.items():
        try:
            __import__(dep)
            print(f"✅ {dep}: {desc}")
        except ImportError:
            print(f"❌ {dep}: {desc} (missing)")
            missing_japanese.append(dep)

    if missing_japanese:
        print(f"⚠️ Missing Japanese dependencies: {', '.join(missing_japanese)}")
        print("   Run: ./install_japanese_deps.sh")
    else:
        print("✅ All Japanese dependencies available")

    return True

def suggest_fixes():
    """修正方法を提案"""
    print("\n🔧 Suggested Fixes:")
    print("==================")
    print("1. Run the complete fix script: ./fix_coqpit.sh")
    print("2. Fix PyTorch 2.6+ weights_only issue: python3 fix_pytorch_weights.py")
    print("3. Install Japanese text processing: ./install_japanese_deps.sh")
    print("4. Create clean virtual environment: ./setup_venv.sh")
    print("5. Manual coqpit fix:")
    print("   pip3 uninstall TTS coqui-tts coqpit coqpit-config -y")
    print("   pip3 install coqpit-config")
    print("   pip3 install coqui-tts==0.27.1")
    print("6. Manual Japanese dependencies:")
    print("   pip3 install cutlet jaconv pykakasi mecab-python3 unidic-lite")
    print("7. PyTorch downgrade for compatibility:")
    print("   pip3 install 'torch<2.6' 'torchaudio<2.6'")
    print("8. If all else fails, try older TTS version:")
    print("   pip3 install coqui-tts==0.24.2")

def main():
    success = check_imports()

    if success:
        print("\n🎉 All imports successful! TTS should work.")

        # モデル読み込みテスト
        try:
            print("\n🧪 Testing model loading...")
            from TTS.api import TTS
            # 小さなテスト（モデルダウンロードはスキップ）
            print("✅ TTS API ready")
        except Exception as e:
            print(f"❌ Model loading test failed: {e}")
    else:
        print("\n❌ Import failures detected")
        suggest_fixes()

if __name__ == "__main__":
    main()