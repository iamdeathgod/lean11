@echo off
setlocal
title Lean11 - Rollback

rem --- Re-launch elevated if needed (env var avoids quoting bugs in paths) ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Administrator rights...
    set "L11_TARGET=%~f0"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath $env:L11_TARGET -Verb RunAs"
    exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Rollback.ps1" -Latest
set "RC=%errorlevel%"
if %RC% neq 0 echo. & echo Rollback exited with code %RC%.

echo.
echo Press any key to close.
pause >nul
exit /b %RC%
