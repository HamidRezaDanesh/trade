@echo off
title ProTraderBot Setup
echo.
echo ========================================
echo    ProTraderBot - First Time Setup
echo ========================================
echo.

cd /d "%~dp0"

echo [1/2] Installing Backend dependencies...
echo.
cd Dashboard\backend
python -m venv venv
call venv\Scripts\activate.bat
pip install -r requirements.txt
call venv\Scripts\deactivate.bat
cd ..\..
echo.
echo [OK] Backend setup complete
echo.

echo [2/2] Installing Frontend dependencies...
echo.
cd Dashboard\frontend
call npm install
cd ..\..
echo.
echo [OK] Frontend setup complete
echo.

echo ========================================
echo    Setup Complete!
echo ========================================
echo.
echo Now run START.bat to launch ProTraderBot
echo.
pause
