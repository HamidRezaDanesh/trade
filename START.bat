@echo off
title ProTraderBot
echo.
echo ========================================
echo    ProTraderBot v2.0.0
echo ========================================
echo.

cd /d "%~dp0"

echo Starting Backend Server...
start "ProTraderBot-Backend" cmd /k "cd /d %~dp0Dashboard\backend && call venv\Scripts\activate.bat && python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload"

echo Waiting 5 seconds for backend...
timeout /t 5 /nobreak >nul

echo Starting Dashboard...
start "ProTraderBot-Dashboard" cmd /k "cd /d %~dp0Dashboard\frontend && npm run dev"

echo.
echo ========================================
echo    ProTraderBot is Running!
echo ========================================
echo.
echo    Dashboard: http://localhost:5173
echo    API:       http://localhost:8000
echo    API Docs:  http://localhost:8000/docs
echo.
echo    Close this window to keep running
echo    Or press any key to exit launcher
echo.
pause >nul
