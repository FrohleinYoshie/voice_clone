#!/bin/bash

echo "🐍 Coqui TTS Virtual Environment Setup"
echo "======================================"

echo "This script creates a clean virtual environment for Coqui TTS"
echo ""

# Check if virtual environment already exists
if [ -d "tts_env" ]; then
    echo "⚠️ Virtual environment 'tts_env' already exists."
    read -p "Do you want to remove it and create a new one? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🗑️ Removing existing virtual environment..."
        rm -rf tts_env
    else
        echo "Using existing virtual environment..."
    fi
fi

# Create virtual environment
if [ ! -d "tts_env" ]; then
    echo "📦 Creating new virtual environment..."
    python3 -m venv tts_env

    if [ ! -d "tts_env" ]; then
        echo "❌ Failed to create virtual environment"
        echo "Please check your Python installation:"
        echo "python3 --version"
        exit 1
    fi
fi

# Activate virtual environment
echo "🔄 Activating virtual environment..."
source tts_env/bin/activate

# Upgrade pip
echo "⬆️ Upgrading pip..."
pip install --upgrade pip

# Install dependencies in correct order
echo ""
echo "📚 Installing dependencies in correct order..."

echo "1. Installing basic dependencies..."
pip install wheel setuptools

echo "2. Installing coqpit-config (correct version)..."
pip install coqpit-config

echo "3. Installing PyTorch (if needed)..."
pip install torch torchaudio

echo "4. Installing Coqui TTS..."
pip install coqui-tts==0.27.1

echo "5. Installing FastAPI dependencies..."
pip install fastapi uvicorn[standard] python-multipart pydantic aiofiles

echo ""
echo "🧪 Testing installation..."
if python -c "from TTS.api import TTS; print('✅ TTS import successful!')"; then
    echo "🎉 Success! Virtual environment setup complete."
    echo ""
    echo "📋 To use this environment:"
    echo "1. Activate: source tts_env/bin/activate"
    echo "2. Run: python main.py"
    echo "3. Deactivate: deactivate"
    echo ""
    echo "💡 Current environment info:"
    echo "Python: $(which python)"
    echo "Pip: $(which pip)"
    python -c "import TTS; print(f'TTS version: {TTS.__version__}')"
else
    echo "❌ Installation failed in virtual environment"
    echo "Trying alternative approach..."

    echo ""
    echo "🔄 Attempting manual installation..."
    pip uninstall TTS coqui-tts coqpit coqpit-config -y

    # Try different installation order
    pip install coqpit-config==0.0.4
    pip install coqui-tts==0.24.2

    if python -c "from TTS.api import TTS; print('✅ Alternative installation successful!')"; then
        echo "🎉 Alternative method worked!"
    else
        echo "❌ All methods failed. Please check the troubleshooting guide."
        exit 1
    fi
fi

echo ""
echo "🚀 Ready to start! Run:"
echo "source tts_env/bin/activate && cd backend && python main.py"