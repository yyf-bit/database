@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist "bin\crime_demo.exe" (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1"
  if errorlevel 1 (
    pause
    exit /b 1
  )
)
"%~dp0bin\crime_demo.exe" %*
pause
