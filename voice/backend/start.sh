#!/bin/bash

echo "🎙️ Voice Clone Service Backend Starting..."
echo "======================================"

# Check Python version
echo "Python version:"
python3 --version

# Check if virtual environment is activated
if [[ "$VIRTUAL_ENV" != "" ]]; then
    echo "✅ Virtual environment: $VIRTUAL_ENV"
else
    echo "⚠️ Virtual environment not detected. Consider using venv."
fi

# Check dependencies
echo ""
echo "Checking dependencies..."
if python3 -c "import torch; print(f'PyTorch: {torch.__version__}')"; then
    echo "✅ PyTorch installed"
else
    echo "❌ PyTorch not installed"
    exit 1
fi

if python3 -c "import TTS; print('✅ Coqui TTS installed')"; then
    echo "✅ Coqui TTS installed"
else
    echo "❌ Coqui TTS import failed"
    echo "Checking for coqpit dependency conflict..."

    # Check if this is a coqpit conflict
    if python3 -c "from TTS.api import TTS" 2>&1 | grep -q "coqpit"; then
        echo "🔧 Detected coqpit dependency conflict - fixing automatically..."
        pip3 uninstall coqpit -y
        pip3 install coqpit-config
        echo "✅ coqpit conflict resolved"

        # Test again
        if python3 -c "import TTS; print('✅ Coqui TTS now working')"; then
            echo "✅ TTS import successful after fix"
        else
            echo "❌ TTS still failing after coqpit fix"
            echo "Run: pip3 install -r requirements.txt"
            exit 1
        fi
    else
        echo "Run: pip3 install -r requirements.txt"
        exit 1
    fi
fi

if python3 -c "import fastapi; print('✅ FastAPI installed')"; then
    echo "✅ FastAPI installed"
else
    echo "❌ FastAPI not installed"
    echo "Run: pip3 install -r requirements.txt"
    exit 1
fi

# Check GPU availability
echo ""
echo "GPU Check:"
if python3 -c "import torch; print(f'CUDA available: {torch.cuda.is_available()}')"; then
    if python3 -c "import torch; print('✅ GPU detected' if torch.cuda.is_available() else '⚠️ GPU not available, using CPU')"; then
        :
    fi
else
    echo "⚠️ GPU check failed"
fi

# Create directories
mkdir -p uploads outputs
echo "✅ Created uploads/ and outputs/ directories"

echo ""
echo "🚀 Starting FastAPI server..."
echo "Access API: http://localhost:8000"
echo "API Docs: http://localhost:8000/docs"
echo ""

# Start the server
python3 -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload