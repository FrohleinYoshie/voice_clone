#!/bin/bash

echo "🎙️ Voice Clone Service Frontend Starting..."
echo "========================================="

# Check Node.js version
echo "Node.js version:"
node --version

# Check npm version
echo "npm version:"
npm --version

# Check if node_modules exists
if [ -d "node_modules" ]; then
    echo "✅ node_modules found"
else
    echo "⚠️ node_modules not found. Installing dependencies..."
    npm install
fi

# Check if backend is running
echo ""
echo "Checking backend connection..."
if curl -s http://localhost:8000/health > /dev/null; then
    echo "✅ Backend is running at http://localhost:8000"
else
    echo "⚠️ Backend not detected at http://localhost:8000"
    echo "Please start the backend first:"
    echo "cd ../backend && python3 main.py"
fi

echo ""
echo "🚀 Starting React development server..."
echo "Frontend: http://localhost:3000"
echo "Backend API: http://localhost:8000"
echo ""

# Start the development server
npm run dev