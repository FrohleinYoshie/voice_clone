#!/bin/bash

echo "🎙️ Voice Clone Service - Full Stack Launcher"
echo "============================================="

# Check if we're in the right directory
if [ ! -f "README.md" ] || [ ! -d "backend" ] || [ ! -d "frontend" ]; then
    echo "❌ Please run this script from the project root directory"
    exit 1
fi

echo "Project structure check: ✅"
echo ""

# Function to check if port is available
check_port() {
    local port=$1
    if lsof -i :$port > /dev/null 2>&1; then
        echo "⚠️ Port $port is already in use"
        return 1
    else
        echo "✅ Port $port is available"
        return 0
    fi
}

# Check ports
echo "Checking ports..."
check_port 8000  # Backend
check_port 3000  # Frontend

echo ""
echo "Choose startup option:"
echo "1) Start Backend only"
echo "2) Start Frontend only"
echo "3) Start both (recommended)"
echo "4) Test API connection"
echo "5) Exit"

read -p "Enter choice [1-5]: " choice

case $choice in
    1)
        echo ""
        echo "🚀 Starting Backend..."
        cd backend
        ./start.sh
        ;;
    2)
        echo ""
        echo "🚀 Starting Frontend..."
        cd frontend
        ./start.sh
        ;;
    3)
        echo ""
        echo "🚀 Starting Full Stack..."
        echo "This will start both backend and frontend in separate terminals"

        # Start backend in new terminal (macOS)
        if [[ "$OSTYPE" == "darwin"* ]]; then
            osascript -e 'tell application "Terminal" to do script "cd '"$(pwd)"'/backend && ./start.sh"'
            sleep 3
            osascript -e 'tell application "Terminal" to do script "cd '"$(pwd)"'/frontend && ./start.sh"'
        # For Linux
        else
            gnome-terminal -- bash -c "cd $(pwd)/backend && ./start.sh; exec bash"
            sleep 3
            gnome-terminal -- bash -c "cd $(pwd)/frontend && ./start.sh; exec bash"
        fi

        echo "✅ Started both services in separate terminals"
        echo ""
        echo "🌐 Access Points:"
        echo "Frontend: http://localhost:3000"
        echo "Backend API: http://localhost:8000"
        echo "API Docs: http://localhost:8000/docs"
        ;;
    4)
        echo ""
        echo "🧪 Testing API connection..."

        if curl -s http://localhost:8000/health > /dev/null; then
            echo "✅ Backend is running"
            curl -s http://localhost:8000/health | python -m json.tool
        else
            echo "❌ Backend is not running"
            echo "Start backend with: cd backend && ./start.sh"
        fi

        echo ""
        if curl -s http://localhost:3000 > /dev/null; then
            echo "✅ Frontend is running"
        else
            echo "❌ Frontend is not running"
            echo "Start frontend with: cd frontend && ./start.sh"
        fi
        ;;
    5)
        echo "👋 Goodbye!"
        exit 0
        ;;
    *)
        echo "❌ Invalid choice"
        exit 1
        ;;
esac