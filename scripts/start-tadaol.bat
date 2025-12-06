@echo off
title TADAOL v5.0 - System Launcher

echo ========================================
echo TADAOL v5.0 - Trading Platform
echo ========================================
echo.

:: Check prerequisites
echo [1/5] Checking prerequisites...
dotnet --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] .NET 9.0 not found. Please install from https://dotnet.microsoft.com
    pause
    exit /b 1
)

node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Node.js not found. Please install from https://nodejs.org
    pause
    exit /b 1
)

echo [SUCCESS] Prerequisites installed
echo.

:: Check database
echo [2/5] Checking database connection...
psql -h localhost -U postgres -d tadaol_db -c "SELECT 1;" >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARNING] PostgreSQL connection failed
    echo Please ensure PostgreSQL is running with database 'tadaol_db'
    echo Default: Host=localhost, User=postgres, Password=12345
    echo.
    set /p continue="Continue anyway? (y/n): "
    if /i not "%continue%"=="y" exit /b 1
) else (
    echo [SUCCESS] Database connected
)
echo.

:: Create logs directory
if not exist "logs" mkdir logs

:: Start backend
echo [3/5] Starting backend API...
cd /d "%~dp0..\src\Tadaol.API"
start "TADAOL Backend" cmd /k "dotnet run --configuration Release --urls http://localhost:7001"

:: Wait for backend
echo [INFO] Waiting for backend to start...
timeout /t 20 /nobreak >nul

:: Test backend
curl -s http://localhost:7001/health >nul 2>&1
if %errorlevel% equ 0 (
    echo [SUCCESS] Backend running on http://localhost:7001
) else (
    echo [WARNING] Backend may still be starting
)
echo.

:: Install frontend dependencies if needed
echo [4/5] Checking frontend dependencies...
cd /d "%~dp0..\TadaolFrontend"
if not exist "node_modules" (
    echo [INFO] Installing dependencies...
    call npm install
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to install dependencies
        pause
        exit /b 1
    )
)

:: Start frontend
echo [INFO] Starting frontend UI...
start "TADAOL Frontend" cmd /k "npm start"

:: Wait for frontend
echo [INFO] Waiting for frontend to start...
timeout /t 15 /nobreak >nul

:: Display information
echo.
echo ========================================
echo TADAOL SYSTEM IS RUNNING
echo ========================================
echo.
echo Frontend:    http://localhost:3000
echo Backend:     http://localhost:7001
echo Health:      http://localhost:7001/health
echo API Docs:    http://localhost:7001/swagger
echo WebSocket:   ws://localhost:7001/tradingHub
echo.
echo Logs:        logs\backend.log, logs\frontend.log
echo.
echo Press Ctrl+C to stop all services
echo.

:: Open browser
start http://localhost:3000

:: Keep script running
:loop
timeout /t 60 /nobreak >nul
goto loop
