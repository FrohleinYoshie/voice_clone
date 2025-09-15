# Development Commands

## Backend Development
```bash
cd backend
python3 main.py                          # Start backend server
python3 -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload  # Alternative start with reload
pip3 install -r requirements.txt         # Install dependencies
black main.py                           # Format code
python3 debug_tts.py                    # Debug TTS issues
python3 test_tts.py                     # Test TTS functionality
```

## Frontend Development
```bash
cd frontend
npm install                             # Install dependencies
npm run dev                            # Start development server (http://localhost:5173)
npm run build                          # Build for production
npm run lint                           # Run ESLint
npm run preview                        # Preview production build
```

## Docker Development Environment
```bash
./docker-dev.sh up                     # Start development environment
./docker-dev.sh down                   # Stop development environment
./docker-dev.sh restart                # Restart services
./docker-dev.sh logs                   # View logs
./docker-dev.sh status                 # Check service status
./docker-dev.sh build                  # Rebuild Docker images
./docker-dev.sh shell                  # Access backend container shell
./docker-dev.sh test                   # Run health checks
./docker-dev.sh clean                  # Clean Docker resources
```

## Testing and Debugging
```bash
python3 test_api.py                    # Test API endpoints
./quick_check.sh                       # Quick health check
curl -X POST "http://localhost:8000/clone-voice" -F "text=Hello world" -F "language=en" -F "speaker_wav=@sample.wav"  # Manual API test
```

## Troubleshooting Scripts
```bash
./fix_coqpit.sh                        # Fix coqpit dependency conflicts
python3 fix_pytorch_weights.py         # Fix PyTorch 2.6+ weights issues
./setup_venv.sh                        # Setup virtual environment
./install_japanese_deps.sh             # Install Japanese text processing dependencies
```

## Production
```bash
./docker-prod.sh                       # Production deployment script
```