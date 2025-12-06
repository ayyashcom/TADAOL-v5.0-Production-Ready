@echo off
echo 🔄 Starting TADAOL Database Migration...
powershell -ExecutionPolicy Bypass -File "%~dp0apply-database-migration.ps1"
pause
