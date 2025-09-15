#!/bin/bash

echo "🇯🇵 Installing Japanese Text Processing Dependencies"
echo "=================================================="

echo "Installing required Japanese processing libraries for TTS..."
echo ""

# Check if already installed
echo "🔍 Checking current installations..."

deps_needed=()

if ! python3 -c "import cutlet" 2>/dev/null; then
    echo "❌ cutlet not installed"
    deps_needed+=("cutlet")
else
    echo "✅ cutlet already installed"
fi

if ! python3 -c "import jaconv" 2>/dev/null; then
    echo "❌ jaconv not installed"
    deps_needed+=("jaconv")
else
    echo "✅ jaconv already installed"
fi

if ! python3 -c "import pykakasi" 2>/dev/null; then
    echo "❌ pykakasi not installed"
    deps_needed+=("pykakasi")
else
    echo "✅ pykakasi already installed"
fi

if ! python3 -c "import MeCab" 2>/dev/null; then
    echo "❌ mecab-python3 not installed"
    deps_needed+=("mecab-python3")
else
    echo "✅ mecab-python3 already installed"
fi

if ! python3 -c "import unidic_lite" 2>/dev/null; then
    echo "❌ unidic-lite not installed"
    deps_needed+=("unidic-lite")
else
    echo "✅ unidic-lite already installed"
fi

echo ""

if [ ${#deps_needed[@]} -eq 0 ]; then
    echo "🎉 All Japanese processing dependencies are already installed!"
    exit 0
fi

echo "📦 Installing missing dependencies: ${deps_needed[*]}"
echo ""

# Install missing dependencies
for dep in "${deps_needed[@]}"; do
    echo "Installing $dep..."
    if pip3 install "$dep"; then
        echo "✅ $dep installed successfully"
    else
        echo "❌ Failed to install $dep"
        echo ""
        echo "💡 Manual installation tips:"
        echo "1. Try with --user flag: pip3 install --user $dep"
        echo "2. Use virtual environment: python3 -m venv venv && source venv/bin/activate"
        echo "3. Check pip3 --version and python3 --version"
    fi
    echo ""
done

echo ""
echo "🧪 Testing Japanese text processing..."

# Test Japanese processing
if python3 -c "
import cutlet
katsu = cutlet.Cutlet()
result = katsu.romaji('こんにちは')
print(f'✅ Japanese processing test successful: こんにちは -> {result}')
" 2>/dev/null; then
    echo "🎉 Japanese text processing is working correctly!"
else
    echo "❌ Japanese text processing test failed"
    echo ""
    echo "🔧 Troubleshooting:"
    echo "1. Try installing all dependencies at once:"
    echo "   pip3 install cutlet jaconv pykakasi mecab-python3 unidic-lite"
    echo ""
    echo "2. Use virtual environment:"
    echo "   python3 -m venv jp_env"
    echo "   source jp_env/bin/activate"
    echo "   pip3 install -r requirements.txt"
    echo ""
    echo "3. Check system dependencies (macOS):"
    echo "   brew install mecab mecab-ipadic"
fi

echo ""
echo "✅ Japanese dependency installation completed!"
echo ""
echo "🚀 You can now restart the backend to use Japanese text processing:"
echo "cd backend && python3 main.py"