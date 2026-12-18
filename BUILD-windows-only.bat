@echo off
chcp 65001 >nul
title ROYALBOSS Build (Windows + Admin only)
echo.
echo  ===================================================
echo    ROYALBOSS Build  -  Windows EXE + Admin EXE only
echo  ===================================================
echo.
echo  Skips the Android SDK and APK, so it is faster.
echo  Output goes to D:\TEMP\APP (or a fallback folder).
echo.
pause
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\setup-and-build.ps1" -NoAndroid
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
