# Voice Clone Service Project Overview

## Purpose
AI voice cloning web service using Coqui TTS that can clone voices from reference audio and generate speech in multiple languages.

## Tech Stack
### Backend
- **FastAPI 0.116.1**: High-performance web API framework
- **Coqui TTS 0.27.1**: Voice synthesis engine (using XTTS v2 model)
- **Python 3.9-3.12**: Supported Python versions
- **PyTorch**: Machine learning framework (with version constraints <2.6 due to compatibility issues)

### Frontend
- **React 19.1.1**: UI library
- **TypeScript 5.8.3**: Type-safe development
- **Vite 7.1.2**: Fast build tool
- **ESLint**: Code linting

## Key Features
- Voice cloning from reference audio (5-30 seconds)
- Multi-language support (English, Japanese, Chinese, Spanish, French, German, Italian, Portuguese, Russian, Korean)
- Real-time processing (tens of seconds from upload to generation)
- Browser playback of generated audio
- Responsive UI for PC and mobile

## Architecture
- Monorepo structure with `frontend/` and `backend/` directories
- Docker-based development environment
- RESTful API with FastAPI backend serving React frontend
- File-based storage for uploads and generated audio