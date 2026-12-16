@echo off
setlocal
cd /d "%~dp0"

if not exist "node_modules" (
    echo Installing frontend dependencies...
    call npm install
)

echo Installing/verifying backend dependencies...
pip install -r requirements.txt --quiet

if not exist ".env" (
    if exist ".env.example" (
        copy ".env.example" ".env" >nul
        echo Created .env from .env.example. Please set GROQ_API_KEY in .env if needed.
    )
)

echo Starting DevPilot FastAPI Backend on http://localhost:8000...
start "DevPilot Backend" cmd /k "uvicorn server.app.main:app --reload --port 8000"

echo Starting DevPilot Vite Frontend on http://localhost:5173...
call npm run dev
