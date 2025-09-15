# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a voice cloning web service using Coqui TTS that generates speech from text using reference audio. The service supports 10+ languages and provides real-time voice synthesis.

**Tech Stack:**
- Backend: FastAPI + Coqui TTS (Python 3.9-3.12)
- Frontend: React 19.1.1 + TypeScript + Vite
- Development: Docker-based environment

## Common Development Commands

### Backend Development
```bash
cd backend
python3 main.py                          # Start backend (http://localhost:8000)
python3 test_api.py                      # Test all API endpoints
black main.py                           # Format code
python3 debug_tts.py                    # Debug TTS issues
```

### Frontend Development
```bash
cd frontend
npm run dev                             # Start frontend (http://localhost:5173)
npm run build                          # Build for production
npm run lint                           # Run ESLint
```

### Docker Environment (Recommended)
```bash
./docker-dev.sh up                     # Start full environment
./docker-dev.sh test                   # Run health checks
./docker-dev.sh logs                   # View service logs
./docker-dev.sh down                   # Stop environment
```

## Architecture

- **Monorepo**: Separate `frontend/` and `backend/` directories
- **API**: RESTful FastAPI backend with CORS for local development
- **Storage**: File-based uploads/outputs (not persistent in containers)
- **TTS**: XTTS v2 model for voice cloning (GPU/CPU adaptive)

## Key Development Notes

### Dependencies & Compatibility
- **Python**: Must use 3.9-3.12 (3.13 not supported by Coqui TTS)
- **PyTorch**: Pinned to <2.6 due to weights_only compatibility issues
- **Japanese Support**: Includes MeCab, cutlet, jaconv for Japanese text processing

### Common Issues & Fixes
```bash
./fix_coqpit.sh                        # Fix coqpit dependency conflicts
python3 fix_pytorch_weights.py         # Fix PyTorch 2.6+ weights issues
./install_japanese_deps.sh             # Install Japanese dependencies
```

### Testing Requirements
Always run before committing:
1. `python3 test_api.py` - Full API test suite
2. `npm run lint` - Frontend linting
3. `./docker-dev.sh test` - Health checks

### Performance Notes
- First TTS model load takes ~30 seconds (downloads model)
- GPU processing: ~10-20 seconds, CPU: ~60-120 seconds
- Recommended: 4GB+ RAM for model loading

## Project Structure

```
├── backend/           # FastAPI service
│   ├── main.py       # Main API endpoints
│   ├── requirements.txt
│   └── debug_tts.py  # TTS debugging
├── frontend/         # React application
│   ├── src/
│   ├── package.json
│   └── vite.config.ts
├── docker-dev.sh     # Development environment
├── test_api.py       # API testing script
└── fix_*.sh          # Troubleshooting scripts
```