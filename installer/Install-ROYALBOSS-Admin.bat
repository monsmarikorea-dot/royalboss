@echo off
rem ROYALBOSS Admin installer launcher (per-user, no admin rights needed).
rem Double-click this file. It runs the PowerShell installer next to it.
setlocal
set "HERE=%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%HERE%Install-RoyalbossAdmin.ps1"
if errorlevel 1 (
  echo.
  echo Install did not complete. See the messages above.
  pause
)
endlocal
