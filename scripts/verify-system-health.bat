@echo off
echo.
echo ========================================
echo 🩺 TADAOL System Health Verification
echo ========================================
echo.

:: Set colors for better visibility
color 0A

:: Initialize counters
set /a passed=0
set /a failed=0
set /a warnings=0

echo 🔄 Starting comprehensive system health check...
echo.

:: 1. Backend Health Check
echo [1/8] 🌐 Checking Backend Health...
curl -k -s https://localhost:7001/health >nul 2>&1
if %errorlevel% equ 0 (
    echo    ✅ Backend is Healthy
    set /a passed+=1
) else (
    echo    ❌ Backend is NOT responding
    set /a failed+=1
)
echo.

:: 2. Frontend Health Check
echo [2/8] 🎨 Checking Frontend Health...
curl -s http://localhost:3000 >nul 2>&1
if %errorlevel% equ 0 (
    echo    ✅ Frontend is Running
    set /a passed+=1
) else (
    echo    ❌ Frontend is NOT responding
    set /a failed+=1
)
echo.

:: 3. Database Connection Check
echo [3/8] 🗄️ Checking Database Connection...
docker-compose exec -T postgres pg_isready -U postgres >nul 2>&1
if %errorlevel% equ 0 (
    echo    ✅ Database is Connected
    set /a passed+=1
) else (
    echo    ❌ Database is NOT connected
    set /a failed+=1
)
echo.

:: 4. Docker Services Check
echo [4/8] 🐳 Checking Docker Services...
docker-compose ps | findstr "Up" >nul 2>&1
if %errorlevel% equ 0 (
    echo    ✅ Docker Services are Running
    set /a passed+=1
) else (
    echo    ❌ Docker Services are NOT running
    set /a failed+=1
)
echo.

:: 5. SSL Certificate Check
echo [5/8] 🔐 Checking SSL Certificate...
curl -k -s https://localhost:7001/health | findstr "healthy" >nul 2>&1
if %errorlevel% equ 0 (
    echo    ✅ SSL Certificate is Valid
    set /a passed+=1
) else (
    echo    ❌ SSL Certificate is NOT valid
    set /a failed+=1
)
echo.

:: 6. WebSocket Connection Check
echo [6/8] 📡 Checking WebSocket Connection...
curl -k -s -I https://localhost:7001/tradingHub | findstr "101" >nul 2>&1
if %errorlevel% equ 0 (
    echo    ✅ WebSocket is Available
    set /a passed+=1
) else (
    echo    ⚠️ WebSocket might have issues (try manual check)
    set /a warnings+=1
)
echo.

:: 7. API Performance Check
echo [7/8] 🚀 Checking API Performance...
for /f "tokens=4 delims= " %%i in ('curl -k -s -o nul -w "%%{time_total}" https://localhost:7001/health') do set response_time=%%i
if %response_time% LSS 0.5 (
    echo    ✅ API Response Time: %response_time%s (Good)
    set /a passed+=1
) else (
    echo    ⚠️ API Response Time: %response_time%s (Slow)
    set /a warnings+=1
)
echo.

:: 8. Log Files Check
echo [8/8] 📊 Checking Log Files...
if exist "src\Tadaol.API\logs\log-%date:~-4,4%-%date:~-10,2%-%date:~-7,2%.txt" (
    echo    ✅ Log Files are Being Created
    set /a passed+=1
) else (
    echo    ⚠️ Log Files might not be creating properly
    set /a warnings+=1
)
echo.

:: Generate Summary Report
echo ========================================
echo 📊 HEALTH CHECK SUMMARY
echo ========================================
echo.
echo ✅ Passed: %passed% tests
echo ⚠️ Warnings: %warnings% tests
echo ❌ Failed: %failed% tests
echo.

:: Calculate Health Score
set /a total=passed+failed+warnings
set /a health_score=(passed*100)/total

if %health_score% GEQ 90 (
    echo 🎉 SYSTEM HEALTH: EXCELLENT (%health_score%%%)
    echo    Your TADAOL system is running perfectly!
) else if %health_score% GEQ 75 (
    echo 👍 SYSTEM HEALTH: GOOD (%health_score%%%)
    echo    Your TADAOL system is running well with minor issues.
) else if %health_score% GEQ 50 (
    echo ⚠️ SYSTEM HEALTH: FAIR (%health_score%%%)
    echo    Your TADAOL system has some issues that need attention.
) else (
    echo 🚨 SYSTEM HEALTH: POOR (%health_score%%%)
    echo    Your TADAOL system needs immediate attention!
)
echo.

:: Detailed Recommendations
if %failed% GTR 0 (
    echo 🔧 IMMEDIATE ACTIONS REQUIRED:
    if %failed% GEQ 1 (
        echo    • Check if all services are running: docker-compose ps
        echo    • Restart services: docker-compose restart
        echo    • Check logs: docker-compose logs
    )
    echo.
)

if %warnings% GTR 0 (
    echo 💡 RECOMMENDATIONS:
    if %warnings% GEQ 1 (
        echo    • Monitor performance regularly
        echo    • Check log files for warnings
        echo    • Consider system optimization
    )
    echo.
)

:: Quick Access Links
echo 🔗 QUICK ACCESS LINKS:
echo    🌐 Backend:        https://localhost:7001/health
echo    📚 Swagger:         https://localhost:7001/swagger
echo    🎨 Frontend:        http://localhost:3000
echo    🗄️ Database:        localhost:5432 (postgres/12345)
echo.

:: Log Files Location
echo 📂 LOG FILES LOCATION:
echo    Backend Logs:    src\Tadaol.API\logs\
echo    Docker Logs:     docker-compose logs
echo    Frontend Logs:   Browser Console (F12)
echo.

:: Additional Commands
echo 🛠️ USEFUL COMMANDS:
echo    View all services:     docker-compose ps
echo    View logs:            docker-compose logs -f
    echo    Restart system:        docker-compose restart
    echo    Stop system:           docker-compose down
    echo    Start system:          docker-compose up -d
echo.

if %failed% GTR 0 (
    echo 🚨 For detailed troubleshooting, see: docs\SYSTEM-VERIFICATION-GUIDE-AR.md
    echo    Or create an issue: https://github.com/ayyashcom/tadaol-platform/issues
    echo.
)

echo ========================================
echo 🏁 Health Check Complete
echo ========================================
echo.

:: Ask if user wants to open browser
set /p open_browser="Open browser to check services? (y/n): "
if /i "%open_browser%"=="y" (
    echo Opening services in browser...
    start https://localhost:7001/health
    start https://localhost:7001/swagger
    start http://localhost:3000
)

echo.
echo 📊 Report saved to: reports\system-health-%date:~-4,4%-%date:~-10,2%-%date:~-7,2%.txt

:: Save report to file
(
    echo TADAOL System Health Report
    echo Generated: %date% %time%
    echo ========================================
    echo Passed: %passed%
    echo Warnings: %warnings%
    echo Failed: %failed%
    echo Health Score: %health_score%%%
    echo ========================================
) > reports\system-health-%date:~-4,4%-%date:~-10,2%-%date:~-7,2%.txt

pause
