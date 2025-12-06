@echo off
title TADAOL v5.0 - Database Setup

echo ========================================
echo TADAOL v5.0 - Database Setup
echo ========================================
echo.

:: Check PostgreSQL is running
echo [1/4] Checking PostgreSQL service...
psql --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] PostgreSQL is not installed or not in PATH
    echo Please install PostgreSQL from https://www.postgresql.org/download/
    pause
    exit /b 1
)

echo [SUCCESS] PostgreSQL found
echo.

:: Try to connect to PostgreSQL
echo [2/4] Testing PostgreSQL connection...
psql -h localhost -U postgres -d postgres -c "SELECT 1;" >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARNING] Cannot connect to PostgreSQL
    echo Please ensure PostgreSQL service is running
    echo Default settings: Host=localhost, Port=5432, User=postgres
    echo.
    echo Common solutions:
    echo 1. Start PostgreSQL service from Services
    echo 2. Check PostgreSQL is running on port 5432
    echo 3. Verify user 'postgres' exists
    echo.
    set /p continue="Continue with database creation attempt? (y/n): "
    if /i not "%continue%"=="y" exit /b 1
) else (
    echo [SUCCESS] PostgreSQL connection working
)
echo.

:: Create database if not exists
echo [3/4] Creating tadaol_db database...
psql -h localhost -U postgres -d postgres -c "SELECT 1 FROM pg_database WHERE datname='tadaol_db';" | find "1" >nul
if %errorlevel% neq 0 (
    echo [INFO] Database does not exist, creating...
    psql -h localhost -U postgres -d postgres -c "CREATE DATABASE tadaol_db;" >nul 2>&1
    if %errorlevel% equ 0 (
        echo [SUCCESS] Database 'tadaol_db' created
    ) else (
        echo [ERROR] Failed to create database
        pause
        exit /b 1
    )
) else (
    echo [INFO] Database 'tadaol_db' already exists
)
echo.

:: Test connection to tadaol_db
echo [4/4] Testing database connection...
psql -h localhost -U postgres -d tadaol_db -c "SELECT 1;" >nul 2>&1
if %errorlevel% equ 0 (
    echo [SUCCESS] Database connection successful
) else (
    echo [ERROR] Cannot connect to tadaol_db
    pause
    exit /b 1
)

echo.
echo ========================================
echo DATABASE SETUP COMPLETE
echo ========================================
echo.
echo Database Details:
echo - Host: localhost
echo - Port: 5432
echo - Database: tadaol_db
echo - User: postgres
echo.
echo Connection String:
echo Host=localhost;Database=tadaol_db;Username=postgres;Password=12345
echo.
echo You can now run: .\scripts\start-tadaol.bat
echo.
pause
