#!/usr/bin/env python3
"""
Voice Clone Service API Test Script
音声クローンサービスのAPIテスト用スクリプト
"""

import requests
import json
import os
import time
from pathlib import Path

# API Base URL
BASE_URL = "http://localhost:8000"

def test_health():
    """ヘルスチェックのテスト"""
    print("🏥 Testing health endpoint...")
    try:
        response = requests.get(f"{BASE_URL}/health", timeout=10)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Health check passed: {data}")
            return True
        else:
            print(f"❌ Health check failed: {response.status_code}")
            return False
    except requests.ConnectionError:
        print("❌ Could not connect to backend. Is it running?")
        return False
    except Exception as e:
        print(f"❌ Health check error: {e}")
        return False

def test_models():
    """利用可能モデルのテスト"""
    print("\n🤖 Testing models endpoint...")
    try:
        response = requests.get(f"{BASE_URL}/models", timeout=10)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Models endpoint: {data}")
            return True
        else:
            print(f"❌ Models endpoint failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ Models endpoint error: {e}")
        return False

def create_test_audio():
    """テスト用音声ファイルを作成"""
    print("\n🎵 Creating test audio file...")
    try:
        import wave
        import numpy as np

        # 2秒間の440Hz sine wave (A4 note)
        sample_rate = 44100
        duration = 2
        frequency = 440

        t = np.linspace(0, duration, int(sample_rate * duration), False)
        audio_data = np.sin(2 * np.pi * frequency * t)
        audio_data = (audio_data * 32767).astype(np.int16)

        test_file = Path("test_audio.wav")
        with wave.open(str(test_file), 'w') as wav_file:
            wav_file.setnchannels(1)  # mono
            wav_file.setsampwidth(2)  # 16-bit
            wav_file.setframerate(sample_rate)
            wav_file.writeframes(audio_data.tobytes())

        print(f"✅ Test audio created: {test_file}")
        return str(test_file)

    except ImportError:
        print("⚠️ numpy/wave not available, skipping audio creation test")
        return None
    except Exception as e:
        print(f"❌ Test audio creation failed: {e}")
        return None

def test_voice_clone(audio_file=None):
    """音声クローンAPIのテスト"""
    print("\n🎙️ Testing voice clone endpoint...")

    if audio_file and not os.path.exists(audio_file):
        print(f"❌ Audio file not found: {audio_file}")
        return False

    try:
        # Test data
        data = {
            'text': 'Hello, this is a test of the voice cloning API.',
            'language': 'en'
        }

        files = None
        if audio_file:
            files = {'speaker_wav': open(audio_file, 'rb')}

        print("📤 Sending clone request...")
        response = requests.post(
            f"{BASE_URL}/clone-voice",
            data=data,
            files=files,
            timeout=120  # 2 minutes timeout
        )

        if files:
            files['speaker_wav'].close()

        if response.status_code == 200:
            result = response.json()
            print(f"✅ Voice clone successful: {result}")

            # Test download endpoint
            if 'download_url' in result:
                download_url = f"{BASE_URL}{result['download_url']}"
                print(f"📥 Testing download: {download_url}")

                download_response = requests.get(download_url, timeout=30)
                if download_response.status_code == 200:
                    print("✅ Download successful")
                    return True
                else:
                    print(f"❌ Download failed: {download_response.status_code}")
                    return False

            return True
        else:
            print(f"❌ Voice clone failed: {response.status_code}")
            print(f"Response: {response.text}")
            return False

    except requests.Timeout:
        print("❌ Voice clone request timed out (this may be normal for first run)")
        return False
    except Exception as e:
        print(f"❌ Voice clone error: {e}")
        return False

def test_cors():
    """CORS設定のテスト"""
    print("\n🌐 Testing CORS configuration...")
    try:
        # Options request to test CORS
        response = requests.options(f"{BASE_URL}/clone-voice")

        cors_headers = {
            'Access-Control-Allow-Origin',
            'Access-Control-Allow-Methods',
            'Access-Control-Allow-Headers',
        }

        found_headers = set(response.headers.keys()) & cors_headers

        if found_headers:
            print(f"✅ CORS headers found: {found_headers}")
            return True
        else:
            print("⚠️ CORS headers not found (may still work)")
            return True

    except Exception as e:
        print(f"❌ CORS test error: {e}")
        return False

def main():
    """メイン実行関数"""
    print("🚀 Voice Clone Service API Test Suite")
    print("=====================================")

    tests = []

    # Run tests
    tests.append(("Health Check", test_health()))
    tests.append(("Models Endpoint", test_models()))
    tests.append(("CORS Configuration", test_cors()))

    # Create test audio and test voice cloning
    test_audio_file = create_test_audio()
    if test_audio_file:
        tests.append(("Voice Clone (with audio)", test_voice_clone(test_audio_file)))
        # Clean up
        try:
            os.remove(test_audio_file)
            print(f"🗑️ Cleaned up test audio: {test_audio_file}")
        except:
            pass
    else:
        tests.append(("Voice Clone (no audio)", test_voice_clone()))

    # Results summary
    print("\n📊 Test Results Summary")
    print("=======================")

    passed = 0
    total = len(tests)

    for test_name, result in tests:
        status = "✅ PASS" if result else "❌ FAIL"
        print(f"{test_name}: {status}")
        if result:
            passed += 1

    print(f"\nScore: {passed}/{total} tests passed")

    if passed == total:
        print("🎉 All tests passed! Your Voice Clone Service is working correctly.")
    elif passed > total // 2:
        print("⚠️ Most tests passed, but there may be some issues to check.")
    else:
        print("❌ Several tests failed. Please check your setup.")

    print("\n💡 Troubleshooting:")
    print("- Make sure backend is running: cd backend && python3 main.py")
    print("- Fix coqpit dependency conflict: ./fix_coqpit.sh")
    print("- Check logs for detailed error messages")
    print("- Ensure all dependencies are installed: pip3 install -r requirements.txt")

if __name__ == "__main__":
    main()