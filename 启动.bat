@echo off
title WMS System Startup

REM Set JAVA_HOME
set JAVA_HOME=C:\Users\admin\.jdks\temurin-1.8.0_462
set PATH=%JAVA_HOME%\bin;%PATH%

echo.
echo ========================================
echo   WMS System - Starting Services
echo ========================================
echo.
echo Java: %JAVA_HOME%
echo.

REM Check MySQL
echo [1/3] Checking MySQL service...
sc query MySQL80 | find "RUNNING" >nul
if errorlevel 1 (
    echo ERROR: MySQL not running
    pause
    exit /b 1
)
echo OK: MySQL running
echo.

REM Check dependencies
echo [2/3] Checking dependencies...
if not exist "src\main\resources\static\node_modules" (
    echo Installing dependencies...
    cd src\main\resources\static
    call npm install
    cd ..\..\..\..
)
echo OK: Dependencies ready
echo.

REM Start backend
echo [3/3] Starting backend...
start "WMS-Backend" cmd /k "cd /d %~dp0 && mvnw.cmd spring-boot:run"
echo Backend starting on port 8080
echo.

REM Wait
echo Waiting 30 seconds for backend...
ping 127.0.0.1 -n 31 >nul

REM Start frontend
echo Starting frontend...
start "WMS-Frontend" cmd /k "cd /d %~dp0src\main\resources\static && npm run dev"
echo Frontend starting on port 5173
echo.

REM Wait
echo Waiting 10 seconds for frontend...
ping 127.0.0.1 -n 11 >nul

echo.
echo ========================================
echo   Services Started!
echo ========================================
echo.
echo Frontend: http://localhost:5173
echo Backend: http://localhost:8080
echo.
echo Opening browser...
start http://localhost:5173

echo.
echo Press any key to show success dialog...
pause >nul

mshta vbscript:Execute("msgbox ""WMS System Started!"" & vbCrLf & vbCrLf & ""Frontend: http://localhost:5173"" & vbCrLf & ""Backend: http://localhost:8080"" & vbCrLf & vbCrLf & ""Services are running in separate windows"",64,""WMS System"":close")

echo.
echo This window can be closed.
echo Services will continue running.
pause
