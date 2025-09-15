# Task Completion Checklist

## Before Committing Changes
1. **Backend Changes**:
   - Run `black main.py` for code formatting
   - Test API endpoints with `python3 test_api.py`
   - Verify backend starts without errors: `python3 main.py`
   - Check for TTS model loading issues

2. **Frontend Changes**:
   - Run `npm run lint` to check for linting errors
   - Run `npm run build` to ensure production build works
   - Test in development mode: `npm run dev`

3. **Docker Environment**:
   - Test with `./docker-dev.sh test` for health checks
   - Ensure services start properly with `./docker-dev.sh up`

4. **Common Issues to Check**:
   - Coqpit dependency conflicts - run `./fix_coqpit.sh` if needed
   - PyTorch weights compatibility - run `python3 fix_pytorch_weights.py` if needed
   - CORS configuration for new frontend ports
   - Japanese text processing dependencies for Japanese language support

## Testing Requirements
- API endpoints should respond correctly
- Frontend should build and run without errors
- Docker containers should start successfully
- TTS model should load without errors (first run may take time)

## Known Dependencies to Watch
- Python version must be 3.9-3.12 (3.13 not supported)
- PyTorch version must be <2.6 due to weights_only compatibility issues
- Node.js 18+ required for frontend
- 4GB+ RAM recommended for TTS model