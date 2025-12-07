@echo off
echo TADAOL v5.0 Long-Running Test Started at %DATE% %TIME% > logs\long-running.txt
:loop
curl -s http://localhost:7001/health >> logs\long-running.txt
echo. >> logs\long-running.txt
timeout /t 300
goto loop
