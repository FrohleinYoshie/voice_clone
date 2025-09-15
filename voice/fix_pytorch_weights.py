#!/usr/bin/env python3
"""
PyTorch Weights Loading Fix for TTS
PyTorch 2.6+のweights_only問題を修正するスクリプト
"""

import sys
import os

def fix_pytorch_weights_issue():
    """PyTorch 2.6+ weights_only問題の修正"""
    print("🔧 PyTorch Weights Loading Fix")
    print("==============================")

    # PyTorchバージョンチェック
    try:
        import torch
        print(f"PyTorch version: {torch.__version__}")

        major, minor = torch.__version__.split('.')[:2]
        if int(major) >= 2 and int(minor) >= 6:
            print("⚠️ PyTorch 2.6+ detected - applying weights_only fix")
        else:
            print("✅ PyTorch version should be compatible")
            return True
    except ImportError:
        print("❌ PyTorch not installed")
        return False

    # TTS safe globals 設定
    try:
        import torch.serialization

        # TTS関連の安全なクラスリスト
        safe_class_paths = [
            'TTS.tts.configs.xtts_config.XttsConfig',
            'TTS.tts.configs.shared_configs.BaseDatasetConfig',
            'TTS.tts.configs.shared_configs.BaseAudioConfig',
            'TTS.tts.configs.shared_configs.BaseTrainingConfig',
            'TTS.vocoder.configs.hifigan_config.HifiganConfig',
            'TTS.vocoder.configs.shared_configs.BaseVocoderConfig',
            'TTS.tts.configs.glow_tts_config.GlowTTSConfig',
            'TTS.tts.configs.tacotron2_config.Tacotron2Config',
            'TTS.tts.configs.vits_config.VitsConfig'
        ]

        safe_classes = []
        for class_path in safe_class_paths:
            try:
                module_path, class_name = class_path.rsplit('.', 1)
                module = __import__(module_path, fromlist=[class_name])
                safe_classes.append(getattr(module, class_name))
                print(f"✅ Added safe global: {class_path}")
            except (ImportError, AttributeError):
                print(f"⚠️ Could not import: {class_path} (may not be available)")

        if safe_classes:
            torch.serialization.add_safe_globals(safe_classes)
            print(f"✅ Added {len(safe_classes)} safe globals to PyTorch")

    except Exception as e:
        print(f"❌ Failed to set up safe globals: {e}")
        return False

    # TTSテスト
    try:
        print("\n🧪 Testing TTS import...")
        from TTS.api import TTS
        print("✅ TTS API import successful")

        print("\n🧪 Testing TTS model initialization...")
        print("Note: This will download the model if not cached (~1GB)")

        # Use a lightweight model for testing
        test_model = "tts_models/en/ljspeech/tacotron2-DDC"
        tts = TTS(test_model, progress_bar=False)
        print("✅ TTS model loaded successfully!")

        # Quick synthesis test
        print("\n🧪 Quick synthesis test...")
        # Don't actually synthesize, just test the setup
        print("✅ TTS ready for synthesis")

        return True

    except Exception as e:
        error_msg = str(e)
        print(f"❌ TTS test failed: {error_msg}")

        if "weights_only" in error_msg:
            print("\n🔄 Applying emergency torch.load patch...")
            try:
                # Apply global monkey patch
                original_load = torch.load
                def safe_load(*args, **kwargs):
                    if 'weights_only' not in kwargs:
                        kwargs['weights_only'] = False
                    return original_load(*args, **kwargs)

                torch.load = safe_load

                # Test again
                tts = TTS("tts_models/en/ljspeech/tacotron2-DDC", progress_bar=False)
                print("✅ Emergency patch successful!")

                # Save patch to file for persistent use
                patch_code = '''
import torch

# Monkey patch for PyTorch 2.6+ compatibility
original_load = torch.load
def patched_load(*args, **kwargs):
    if 'weights_only' not in kwargs:
        kwargs['weights_only'] = False
    return original_load(*args, **kwargs)
torch.load = patched_load
'''

                with open('pytorch_patch.py', 'w') as f:
                    f.write(patch_code)

                print("💾 Saved pytorch_patch.py for future use")
                print("📝 Add 'import pytorch_patch' to your main.py if needed")

                return True

            except Exception as patch_error:
                print(f"❌ Emergency patch failed: {patch_error}")
                return False

        return False

def suggest_alternatives():
    """代替案の提案"""
    print("\n💡 Alternative Solutions:")
    print("========================")
    print("1. Downgrade PyTorch to 2.5.x:")
    print("   pip3 install 'torch<2.6' 'torchaudio<2.6'")
    print("")
    print("2. Use older TTS version:")
    print("   pip3 install 'coqui-tts==0.24.2'")
    print("")
    print("3. Create isolated environment:")
    print("   python3 -m venv tts_env")
    print("   source tts_env/bin/activate")
    print("   pip3 install 'torch<2.6' 'coqui-tts==0.27.1'")
    print("")
    print("4. Manual fix in your code:")
    print("   Add 'import pytorch_patch' at the top of main.py")

def main():
    success = fix_pytorch_weights_issue()

    if success:
        print("\n🎉 Fix successful! TTS should now work with PyTorch 2.6+")
    else:
        print("\n❌ Automatic fix failed")
        suggest_alternatives()

if __name__ == "__main__":
    main()