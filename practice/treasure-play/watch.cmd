@echo off
setlocal
if not exist "%~dp0index.html" exit /b 1
start "" "http://127.0.0.1:8765/index.html?live&replay=three-spawns"
python -m http.server 8765 --bind 127.0.0.1 --directory "%~dp0."
if errorlevel 1 pause
