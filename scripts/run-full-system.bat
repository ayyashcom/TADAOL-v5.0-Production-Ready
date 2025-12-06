@echo off
echo ========================================
echo TADAOL v5.0 - Full System Runner
echo ========================================
echo.

REM Check if .NET is installed
dotnet --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] .NET 9.0 is not installed or not in PATH
    echo Please install .NET 9.0 from https://dotnet.microsoft.com/download
    pause
    exit /b 1
)

REM Check if Node.js is installed
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Node.js is not installed or not in PATH
    echo Please install Node.js from https://nodejs.org/
    pause
    exit /b 1
)

REM Check if PostgreSQL is running
echo [INFO] Checking PostgreSQL connection...
psql -h localhost -U postgres -d postgres -c "SELECT 1;" >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARNING] PostgreSQL connection failed. Please ensure PostgreSQL is running.
    echo Default connection: Host=localhost, User=postgres, Database=postgres
    echo.
    pause
)

REM Check if Redis is running
echo [INFO] Checking Redis connection...
redis-cli ping >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARNING] Redis connection failed. Please ensure Redis is running.
    echo Redis should be running on localhost:6379
    echo.
    pause
)

echo.
echo [INFO] Starting TADAOL Full System...
echo [INFO] This will start both Backend and Frontend
echo.

REM Create logs directory if not exists
if not exist "logs" mkdir logs

REM Start Backend in background
echo [BACKEND] Starting .NET API on port 7001...
start "TADAOL Backend" cmd /c "cd /d %~dp0..\src\Tadaol.API && dotnet run --configuration Release --urls http://localhost:7001 > ..\..\logs\backend.log 2>&1"

REM Wait for backend to start
echo [INFO] Waiting for backend to start...
timeout /t 15 /nobreak >nul

REM Check if backend is running
curl -s http://localhost:7001/health >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Backend failed to start properly. Check logs\backend.log
    pause
    exit /b 1
)

echo [SUCCESS] Backend is running on http://localhost:7001
echo.

REM Install Frontend dependencies if needed
echo [FRONTEND] Checking dependencies...
if not exist "%~dp0..\TadaolFrontend\node_modules" (
    echo [INFO] Installing frontend dependencies...
    cd /d "%~dp0..\TadaolFrontend"
    npm install
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to install frontend dependencies
        pause
        exit /b 1
    )
    cd /d "%~dp0.."
)

REM Start Frontend in background
echo [FRONTEND] Starting React development server on port 3000...
start "TADAOL Frontend" cmd /c "cd /d %~dp0..\TadaolFrontend && npm start > ..\..\logs\frontend.log 2>&1"

REM Wait for frontend to start
echo [INFO] Waiting for frontend to start...
timeout /t 10 /nobreak >nul

REM Check if frontend is running
curl -s http://localhost:3000 >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARNING] Frontend may still be starting. Check logs\frontend.log
) else (
    echo [SUCCESS] Frontend is running on http://localhost:3000
)

echo.
echo ========================================
echo TADAOL SYSTEM IS RUNNING
echo ========================================
echo Backend API:  http://localhost:7001
echo Frontend UI:   http://localhost:3000
echo Health Check:   http://localhost:7001/health
echo API Docs:       http://localhost:7001/swagger
echo.
echo Logs location:  logs\backend.log and logs\frontend.log
echo.
echo Press any key to stop all services...
pause >nul

REM Stop all processes
echo [INFO] Stopping TADAOL services...
taskkill /f /im dotnet.exe >nul 2>&1
taskkill /f /im node.exe >nul 2>&1
echo [SUCCESS] All services stopped
echo.
pause
