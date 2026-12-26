@echo off
title MediLocker - Shutdown
echo ============================================
echo       MediLocker EHR - Shutting Down
echo ============================================
echo.

:: Kill node processes on backend port
echo Stopping Backend (port 4000)...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :4000 ^| findstr LISTENING') do taskkill /PID %%a /F >nul 2>&1

:: Kill node processes on frontend port
echo Stopping Frontend (port 5173)...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :5173 ^| findstr LISTENING') do taskkill /PID %%a /F >nul 2>&1

echo.
echo All MediLocker servers stopped.
pause
