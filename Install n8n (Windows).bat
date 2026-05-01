@echo off
REM Double-click launcher for Windows users.
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install.ps1"
echo.
echo (Installer finished with exit code %ERRORLEVEL%)
pause
endlocal
