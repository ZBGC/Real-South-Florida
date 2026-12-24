@echo off
if not exist "%~dp0installer\setup.json" (
  echo Extract the whole zip into a folder first, then start Install.bat from that folder.
  echo.
  pause
  exit /b 1
)
if "%~1"=="" (
  start "" /min powershell -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0Install.ps1"
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1" %*
  echo.
  pause
)
