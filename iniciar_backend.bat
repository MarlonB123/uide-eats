@echo off
cd /d "%~dp0backend"
echo Iniciando backend UIDE Eats en http://localhost:8000 ...
python -m uvicorn main:app --host 0.0.0.0 --port 8000
pause
