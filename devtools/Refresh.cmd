@echo off
setlocal
pwsh.exe -NoProfile -File "%~dp0..\tools\check.ps1" -AtlasOnly
if errorlevel 1 (
  echo Refresh failed. Check PowerShell 7 and Godot 4.6.1 above.
  pause
  exit /b 1
)
start "" "%~dp0..\dist\TidalRush-Atlas.html"
