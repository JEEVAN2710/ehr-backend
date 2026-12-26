@echo off
title MediLocker - Startup
echo ============================================
echo        MediLocker EHR - Starting Up
echo ============================================
echo.

cd /d D:\EHR

:: Start Backend
echo [1/2] Starting Backend (port 4000)...
start "MediLocker Backend" cmd /k "cd /d D:\EHR\backend && npm run dev"

:: Small delay to let backend initialize first
timeout /t 3 /nobreak >nul

:: Start Frontend
echo [2/2] Starting Frontend (port 5173)...
start "MediLocker Frontend" cmd /k "cd /d D:\EHR\frontend && npm run dev"

echo.
echo ============================================
echo   Backend  : http://localhost:4000
echo   Frontend : http://localhost:5173
echo ============================================
echo.
echo Both servers launched in separate windows.
echo Close this window anytime - servers will keep running.
pause
