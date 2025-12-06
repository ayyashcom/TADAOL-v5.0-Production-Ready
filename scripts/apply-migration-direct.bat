@echo off
echo 🔄 Starting TADAOL Database Migration Direct...
powershell -ExecutionPolicy Bypass -File "%~dp0apply-migration-direct.ps1"
pause
