@echo off
REM TADAOL v5.0 - 24/7 Operation Launcher
REM تشغيل TADAOL v5.0 على مدار 24 ساعة
REM Created: 2025-12-06 20:45:00 UTC
REM Purpose: Launch all components for continuous operation

title TADAOL v5.0 - 24/7 Operation Mode

echo ========================================================
echo TADAOL v5.0 - Starting 24/7 Operation Mode
echo ========================================================
echo Time: %date% %time%
echo ========================================================

REM Create necessary directories
if not exist logs mkdir logs
if not exist alerts mkdir alerts
if not exist reports mkdir reports

REM Start logging
echo Starting 24/7 operation... > logs/startup-24-7-%date:~-4,4%%date:~-10,2%%date:~-7,2%.log
echo Startup Time: %date% %time% >> logs/startup-24-7-%date:~-4,4%%date:~-10,2%%date:~-7,2%.log

echo.
echo [1/4] Starting TADAOL API Service...
start "TADAOL API" /MIN cmd /c "cd /d %~dp0 && dotnet run --project src/Tadaol.API/Tadaol.API.csproj > logs/api-service-%date:~-4,4%%date:~-10,2%%date:~-7,2%.log 2>&1"
timeout /t 10 /nobreak >nul

echo [2/4] Starting Advanced Monitor Service...
start "TADAOL Monitor" /MIN powershell -ExecutionPolicy Bypass -File "%~dp0scripts\advanced-monitor.ps1" -NonStop
timeout /t 5 /nobreak >nul

echo [3/4] Starting Background Trading Monitor...
start "Trading Monitor" /MIN powershell -ExecutionPolicy Bypass -File "%~dp0scripts\monitor-trading-activity.ps1"
timeout /t 5 /nobreak >nul

echo [4/4] Verifying All Services...
timeout /t 15 /nobreak >nul

REM Check if services are running
echo.
echo Checking service status...
tasklist | findstr "dotnet" >nul
if %errorlevel% equ 0 (
    echo ✅ API Service: RUNNING
) else (
    echo ❌ API Service: NOT RUNNING
)

tasklist | findstr "powershell" >nul
if %errorlevel% equ 0 (
    echo ✅ Monitor Services: RUNNING
) else (
    echo ❌ Monitor Services: NOT RUNNING
)

echo.
echo ========================================================
echo TADAOL v5.0 - 24/7 Operation Status
echo ========================================================
echo Start Time: %date% %time%
echo Log Directory: logs\
echo Alert Directory: alerts\
echo Report Directory: reports\
echo.
echo API Health: http://localhost:7001/health
echo Monitor Log: logs\advanced-monitor-%date:~-4,4%%date:~-10,2%%date:~-7,2%.log
echo.
echo Press any key to stop all services (Ctrl+C to cancel)
echo ========================================================

REM Wait for user input to stop
pause >nul

echo.
echo Stopping all TADAOL services...
taskkill /f /im dotnet.exe /fi "WINDOWTITLE eq TADAOL API*" 2>nul
taskkill /f /im powershell.exe /fi "WINDOWTITLE eq TADAOL*" 2>nul
taskkill /f /im powershell.exe /fi "WINDOWTITLE eq Trading Monitor*" 2>nul

echo Services stopped. Operation ended at: %date% %time%
echo.
pause
