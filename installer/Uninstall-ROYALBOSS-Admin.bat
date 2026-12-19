@echo off
rem ROYALBOSS Admin uninstaller launcher (per-user).
setlocal
set "HERE=%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%HERE%Uninstall-RoyalbossAdmin.ps1"
endlocal
