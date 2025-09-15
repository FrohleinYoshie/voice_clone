#!/usr/bin/env python3
"""
TTSインポートテスト用スクリプト
"""

import os
import sys

# Coqui TTSライセンス同意を自動化
os.environ['COQUI_TOS_AGREED'] = '1'

# 非対話的環境での標準入力を模擬
if not sys.stdin.isatty():
    print("📋 Non-interactive environment detected - auto-agreeing to TTS license")
    import io
    original_stdin = sys.stdin
    sys.stdin = io.StringIO('y\n')

try:
    from TTS.api import TTS
    print('✅ TTS import successful')

    # 標準入力を復元
    if not sys.stdin.isatty() and 'original_stdin' in locals():
        sys.stdin = original_stdin

except Exception as e:
    # 標準入力を復元（エラー時も）
    if not sys.stdin.isatty() and 'original_stdin' in locals():
        sys.stdin = original_stdin

    print(f'❌ TTS import failed: {e}')
    exit(1)