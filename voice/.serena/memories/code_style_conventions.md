# Code Style and Conventions

## Backend (Python)
- **Formatter**: Black for code formatting
- **Framework**: FastAPI with async/await patterns
- **Type hints**: Use Python type hints
- **Error handling**: Use FastAPI HTTPException for API errors
- **File structure**: Single main.py file for API endpoints
- **Dependencies**: Requirements managed in requirements.txt with version pinning

## Frontend (TypeScript/React)
- **TypeScript**: Strict TypeScript configuration
- **Linting**: ESLint with React hooks and TypeScript rules
- **Framework**: React 19.1.1 with functional components
- **Build tool**: Vite for development and building
- **File structure**: Standard React project structure in src/

## General Conventions
- **Japanese comments**: Codebase includes Japanese comments and documentation
- **Docker**: Containerized development environment preferred
- **Environment variables**: Use for configuration (e.g., COQUI_TOS_AGREED)
- **Path handling**: Use pathlib.Path for file operations
- **Error messages**: Bilingual error messages (English/Japanese)

## Configuration Files
- **ESLint**: Modern flat config format in eslint.config.js
- **TypeScript**: Multiple tsconfig files (app, node)
- **Docker**: Multi-stage builds with specific base images
- **CORS**: Configured for local development ports (3000, 5173)