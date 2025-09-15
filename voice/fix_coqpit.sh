#!/bin/bash

echo "🔧 Coqui TTS Complete Dependency Fix Script"
echo "==========================================="

echo "This script fixes all Coqui TTS issues:"
echo "- coqpit dependency conflicts"
echo "- PyTorch 2.6+ weights_only problems"
echo "- Version compatibility issues"
echo ""

# Function to test TTS import
test_tts() {
    python3 -c "from TTS.api import TTS; print('✅ TTS import successful!')" 2>/dev/null
    return $?
}

# Check PyTorch version
echo "🔍 Checking PyTorch version..."
pytorch_version=$(python3 -c "import torch; print(torch.__version__)" 2>/dev/null)
if [ $? -eq 0 ]; then
    echo "PyTorch version: $pytorch_version"

    # Check if PyTorch 2.6+
    if python3 -c "import torch; major, minor = torch.__version__.split('.')[:2]; exit(0 if int(major) < 2 or (int(major) == 2 and int(minor) < 6) else 1)" 2>/dev/null; then
        echo "✅ PyTorch version should be compatible"
    else
        echo "⚠️ PyTorch 2.6+ detected - will apply weights_only fix"
        pytorch26_detected=true
    fi
else
    echo "❌ PyTorch not installed"
fi

echo ""
echo "🧪 Testing current TTS status..."
if test_tts; then
    echo "✅ TTS is already working correctly!"
    exit 0
fi

echo "❌ TTS import failed. Starting complete fix..."
echo ""

echo "🗑️ Step 1: Complete cleanup of conflicting packages..."
pip3 uninstall TTS -y 2>/dev/null
pip3 uninstall coqui-tts -y 2>/dev/null
pip3 uninstall coqpit -y 2>/dev/null
pip3 uninstall coqpit-config -y 2>/dev/null

echo ""
echo "📦 Step 2: Installing correct dependencies in proper order..."

# Install coqpit first (the correct one)
echo "Installing coqpit-config..."
pip3 install coqpit-config

# Install Coqui TTS
echo "Installing coqui-tts..."
pip3 install coqui-tts==0.27.1

echo ""
echo "🧪 Step 3: Testing installation..."
if test_tts; then
    echo "🎉 Success! Coqui TTS is now working correctly."
    echo ""
    echo "You can now run:"
    echo "cd backend && python3 main.py"
else
    echo "❌ Installation still failed. Trying alternative method..."

    echo ""
    echo "🔄 Alternative fix: Installing from different source..."

    # Try installing with specific versions
    pip3 uninstall TTS coqui-tts coqpit coqpit-config -y 2>/dev/null

    echo "Installing specific compatible versions..."
    pip3 install coqpit-config==0.0.4
    pip3 install coqui-tts==0.24.2  # Trying slightly older version

    if test_tts; then
        echo "🎉 Alternative method successful!"
    else
        echo "❌ All automatic fixes failed."

        # Try PyTorch downgrade if 2.6+ was detected
        if [ "$pytorch26_detected" = true ]; then
            echo ""
            echo "🔄 Final attempt: PyTorch downgrade (2.6+ compatibility issue)"
            echo "Installing PyTorch 2.5.x for better compatibility..."

            pip3 uninstall torch torchaudio -y
            pip3 install 'torch<2.6' 'torchaudio<2.6'

            # Try installing TTS again
            pip3 install coqui-tts==0.27.1

            if test_tts; then
                echo "🎉 PyTorch downgrade successful!"
            else
                echo "❌ PyTorch downgrade also failed"
            fi
        fi

        if ! test_tts; then
            echo ""
            echo "💡 Manual steps to try:"
            echo "1. Run PyTorch weights fix:"
            echo "   python3 fix_pytorch_weights.py"
            echo ""
            echo "2. Create a new virtual environment:"
            echo "   python3 -m venv tts_env"
            echo "   source tts_env/bin/activate"
            echo "   pip3 install --upgrade pip"
            echo "   pip3 install 'torch<2.6' 'torchaudio<2.6'"
            echo "   pip3 install coqpit-config"
            echo "   pip3 install coqui-tts==0.27.1"
            echo ""
            echo "3. If still failing, try system-specific install:"
            echo "   brew install python@3.11  # Use Python 3.11 specifically"
            exit 1
        fi
    fi
fi

echo ""
echo "🇯🇵 Checking Japanese text processing dependencies..."
if python3 -c "import cutlet" 2>/dev/null; then
    echo "✅ Japanese dependencies already installed"
else
    echo "⚠️ Japanese dependencies missing - installing now..."
    ./install_japanese_deps.sh
fi

echo ""
echo "✅ Fix completed successfully!"