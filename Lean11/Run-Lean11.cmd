@echo off
setlocal
title Lean11

rem --- Re-launch elevated if needed (env var avoids quoting bugs in paths) ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Administrator rights...
    set "L11_TARGET=%~f0"
    set "L11_LEVEL=%~1"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "if ($env:L11_LEVEL) { Start-Process -FilePath $env:L11_TARGET -ArgumentList $env:L11_LEVEL -Verb RunAs } else { Start-Process -FilePath $env:L11_TARGET -Verb RunAs }"
    exit /b
)

set "LEVEL=%~1"
if "%LEVEL%"=="" (
    echo ============================================================
    echo   Lean11 - Windows 11 tune-up
    echo   Run Preview.cmd first if you have not reviewed the list.
    echo ============================================================
    echo.
    echo   1 - Safe       ^(privacy, telemetry and tasks only^)
    echo   2 - Balanced   ^(default: adds services, apps and cleanup^)
    echo   3 - Aggressive ^(adds deep disk cleanup; partly irreversible^)
    echo.
    choice /c 123 /n /d 2 /t 30 /m "Choose a level [1/2/3, default 2]: "
    if errorlevel 3 set "LEVEL=Aggressive"
    if not defined LEVEL if errorlevel 2 set "LEVEL=Balanced"
    if not defined LEVEL set "LEVEL=Safe"
)

echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Lean11.ps1" -Level "%LEVEL%"
set "RC=%errorlevel%"
if %RC% neq 0 echo. & echo Lean11 exited with code %RC%.

echo.
echo Press any key to close.
pause >nul
exit /b %RC%
