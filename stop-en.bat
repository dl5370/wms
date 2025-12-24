@echo off
chcp 65001 >nul
color 0C
title Stop WMS Services

echo.
echo ========================================
echo   Stopping WMS Services
echo ========================================
echo.

echo [1/3] Stopping backend service (port 8080)...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :8080 ^| findstr LISTENING') do (
    echo    Found process PID: %%a
    taskkill /F /PID %%a >nul 2>&1
    if errorlevel 1 (
        echo    Failed to stop backend
    ) else (
        echo    Backend stopped successfully
    )
)
echo.

echo [2/3] Stopping frontend service (port 5173)...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :5173 ^| findstr LISTENING') do (
    echo    Found process PID: %%a
    taskkill /F /PID %%a >nul 2>&1
    if errorlevel 1 (
        echo    Failed to stop frontend
    ) else (
        echo    Frontend stopped successfully
    )
)
echo.

echo [3/3] Stopping all java and node processes...
taskkill /F /IM java.exe /T >nul 2>&1
taskkill /F /IM node.exe /T >nul 2>&1
echo    All processes stopped
echo.

echo ========================================
echo   All services stopped
echo ========================================
echo.
pause
