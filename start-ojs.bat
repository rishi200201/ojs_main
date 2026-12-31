@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-ojs.ps1"
if %ERRORLEVEL% EQU 0 (
    start "" "http://127.0.0.1:8000/index.php/bjisa"
) else (
    pause
)
