@echo off
cd /d "%~dp0frontend\src"
echo Iniciando frontend UIDE Eats en http://localhost:3000 ...
start http://localhost:3000
python -m http.server 3000
pause
