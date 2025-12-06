@echo off
:: TADAOL v5.0 - Full System Startup Script with Auto-Launch
:: هذا السكريبت يقوم بتشغيل النظام الكامل (Backend + Frontend + Auto Browser)

echo.
echo ============================================================
echo        TADAOL v5.0 - Full System Launcher
echo ============================================================
echo.

:: 1. تحرير المنافذ (إنهاء العمليات على 7001 و 3000)
echo === 1. Terminating previous processes (Port Liberation) ===
FOR /F "tokens=5" %%a IN ('netstat -ano ^| findstr :7001') DO (
    IF NOT "%%a"=="" (
        TASKKILL /PID %%a /F >nul 2>&1
        echo Terminated PID %%a (Port 7001)
    )
)
FOR /F "tokens=5" %%a IN ('netstat -ano ^| findstr :3000') DO (
    IF NOT "%%a"=="" (
        TASKKILL /PID %%a /F >nul 2>&1
        echo Terminated PID %%a (Port 3000)
    )
)
echo Ports checked and cleared.
echo.

:: 2. تشغيل الـ Backend (Tadaol.API)
echo === 2. Starting Backend API on http://localhost:7001 ===
echo Backend is starting in a new window...
start "Tadaol Backend API" cmd /k "cd src\Tadaol.API && echo Starting TADAOL Backend... && dotnet run --urls http://localhost:7001 --no-build"

:: 3. الانتظار لبدء تشغيل الـ Backend
echo === 3. Waiting for Backend to initialize ===
echo Waiting 15 seconds for backend startup...
timeout /t 15 /nobreak >nul
echo Backend should be starting up...
echo.

:: 4. تشغيل الـ Frontend (React UI)
echo === 4. Starting Frontend UI (React) on http://localhost:3000 ===
echo Frontend is starting in a new window...
start "Tadaol Frontend UI" cmd /k "cd TadaolFrontend && echo Starting TADAOL Frontend... && npm start"

:: 5. الانتظار لبدء تشغيل الواجهة الأمامية
echo === 5. Waiting for Frontend to initialize ===
echo Waiting 5 seconds for frontend startup...
timeout /t 5 /nobreak >nul
echo Frontend should be starting up...
echo.

:: 6. فتح المتصفح تلقائياً
echo === 6. Launching Browser Automatically ===
echo Opening http://localhost:3000 in default browser...
start "" "http://localhost:3000"

echo.
echo ============================================================
echo         TADAOL System Fully Launched
echo ============================================================
echo.
echo 🚀 System Components:
echo    ✅ Backend API: http://localhost:7001
echo    ✅ Frontend UI: http://localhost:3000
echo    ✅ API Documentation: http://localhost:7001/swagger
echo    ✅ Health Checks: http://localhost:7001/health
echo.
echo 📊 Access Points:
echo    • Trading Platform: http://localhost:3000
echo    • API Swagger UI: http://localhost:7001/swagger
echo    • Health Status: http://localhost:7001/health/live
echo.
echo 🔧 Development Notes:
echo    • Backend runs in separate window with detailed logs
echo    • Frontend runs with hot-reload enabled
echo    • Browser launched automatically
echo    • Check console for any errors (F12)
echo.
echo 🎯 Transparency Verification:
echo    • Backend Console: Look for "Using FCS API provider" or "Using Binance provider"
echo    • Frontend Console: Press F12 and check for red errors
echo    • Health Check: Visit http://localhost:7001/health/ready
echo.
echo To stop the system, close the individual windows or press Ctrl+C in each window.
echo.
echo ============================================================
echo TADAOL v5.0 - Trading Platform Ready!
echo ============================================================
echo.
pause
