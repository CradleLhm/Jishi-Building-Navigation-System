@echo off
title Fluid Navigation

echo Starting Fluid Navigation server...
start "FluidNav Server" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve.ps1"

echo Waiting for server to start...
timeout /t 2 /nobreak >nul

echo Opening browser...
start http://localhost:8080

echo.
echo Server is running. Close the "FluidNav Server" window to stop.
pause
