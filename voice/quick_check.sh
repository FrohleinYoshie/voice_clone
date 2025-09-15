#!/bin/bash

echo "🚀 Voice Clone Service Quick Health Check"
echo "========================================"

# Function to check if port is in use
check_port() {
    local port=$1
    if lsof -i :$port > /dev/null 2>&1; then
        echo "✅ Port $port is in use"
        return 0
    else
        echo "❌ Port $port is not in use"
        return 1
    fi
}

echo "1. 📊 Port Check"
echo "==============="
check_port 8000  # Backend
backend_running=$?

check_port 5173  # Frontend (Vite)
frontend_vite=$?

check_port 3000  # Frontend (alternative)
frontend_alt=$?

if [ $frontend_vite -eq 0 ] || [ $frontend_alt -eq 0 ]; then
    frontend_running=0
    echo "✅ Frontend is running"
else
    frontend_running=1
    echo "❌ Frontend is not running"
fi

echo ""
echo "2. 🐍 Environment Check"
echo "======================"

# Check PyTorch version
pytorch_version=$(python3 -c "import torch; print(torch.__version__)" 2>/dev/null)
if [ $? -eq 0 ]; then
    echo "PyTorch version: $pytorch_version"

    # Check if PyTorch 2.6+
    if python3 -c "import torch; major, minor = torch.__version__.split('.')[:2]; exit(0 if int(major) < 2 or (int(major) == 2 and int(minor) < 6) else 1)" 2>/dev/null; then
        echo "✅ PyTorch version compatible"
    else
        echo "⚠️ PyTorch 2.6+ detected - may need weights_only fix"
    fi
else
    echo "❌ PyTorch not installed"
fi

echo ""
echo "3. 🏥 Backend Health Check"
echo "=========================="
if [ $backend_running -eq 0 ]; then
    if curl -s http://localhost:8000/health > /dev/null; then
        echo "✅ Backend responding"

        # Check TTS status
        health_data=$(curl -s http://localhost:8000/health)
        tts_loaded=$(echo "$health_data" | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('tts_loaded', False))")

        if [ "$tts_loaded" = "True" ]; then
            echo "✅ TTS model loaded successfully"
        else
            echo "❌ TTS model not loaded"
            tts_error=$(echo "$health_data" | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('tts_error', 'Unknown error'))" 2>/dev/null)
            echo "   Error: $tts_error"

            # Check if it's a PyTorch 2.6+ issue
            if echo "$tts_error" | grep -q "weights_only\|WeightsUnpickler"; then
                echo "   🔧 This looks like a PyTorch 2.6+ compatibility issue"
                echo "   Try: python3 fix_pytorch_weights.py"
            fi
        fi
    else
        echo "❌ Backend not responding"
    fi
else
    echo "❌ Backend not running"
fi

echo ""
echo "4. 🌐 CORS Check"
echo "==============="
if [ $backend_running -eq 0 ]; then
    cors_headers=$(curl -s -I -X OPTIONS http://localhost:8000/clone-voice | grep -i access-control)
    if [ -n "$cors_headers" ]; then
        echo "✅ CORS headers present"
    else
        echo "⚠️ CORS headers not found (may still work)"
    fi
fi

echo ""
echo "5. 📋 Summary & Next Steps"
echo "=========================="

if [ $backend_running -eq 0 ] && [ $frontend_running -eq 0 ]; then
    echo "🎉 Both services are running!"

    if [ "$tts_loaded" = "True" ]; then
        echo "✅ System is ready for voice cloning"
        echo ""
        echo "🌐 Access your service:"
        if [ $frontend_vite -eq 0 ]; then
            echo "   Frontend: http://localhost:5173"
        else
            echo "   Frontend: http://localhost:3000"
        fi
        echo "   Backend API: http://localhost:8000"
        echo "   API Docs: http://localhost:8000/docs"
    else
        echo "⚠️ TTS not ready - fix required"
        echo ""
        echo "🔧 Run fix commands:"
        echo "   ./fix_coqpit.sh                     # Complete fix (coqpit + PyTorch)"
        echo "   python3 fix_pytorch_weights.py      # PyTorch 2.6+ specific fix"
        echo "   ./setup_venv.sh                     # Clean environment"
        echo "   cd backend && python3 debug_tts.py  # Detailed diagnosis"
    fi
else
    echo "❌ Services not running"
    echo ""
    echo "🚀 Start services:"
    if [ $backend_running -ne 0 ]; then
        echo "   Backend: cd backend && python3 main.py"
    fi
    if [ $frontend_running -ne 0 ]; then
        echo "   Frontend: cd frontend && npm run dev"
    fi
    echo "   Full stack: ./start.sh"
fi