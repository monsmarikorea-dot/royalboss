@echo off
chcp 65001 >nul
title ROYALBOSS Build
echo.
echo  ===================================================
echo    ROYALBOSS Auto Build  (do not close this window)
echo  ===================================================
echo.
echo  Prepares dev tools (git, Flutter, Java, Android SDK)
echo  into D:\DEV (or your system drive if D: is missing),
echo  then builds. No administrator rights needed.
echo  First run may take 10-30 min (downloads).
echo  Output goes to D:\TEMP\APP (or a fallback folder).
echo.
echo  Korean guide: open BUILD-README-ko.md
echo.
pause
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\setup-and-build.ps1"
set RB_RC=%ERRORLEVEL%
echo.
if not "%RB_RC%"=="0" (
  echo  [ERROR] Build stopped. Read the messages above,
  echo          or double-click this file again to resume.
) else (
  echo  [DONE] Check the output folder shown above.
)
echo.
pause
