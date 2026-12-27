@echo off
setlocal
title Lean11 - Preview (no changes)

set "LEVEL=%~1"
if "%LEVEL%"=="" (
    echo ============================================================
    echo   Lean11 PREVIEW
    echo   This shows what Lean11 would change. Nothing is modified.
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
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Lean11.ps1" -DryRun -Level "%LEVEL%"
set "RC=%errorlevel%"
if %RC% neq 0 echo. & echo Preview exited with code %RC%.

echo.
echo Press any key to close.
pause >nul
exit /b %RC%
