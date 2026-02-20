@echo off
setlocal

title Keep Windows Awake

rem ==============================
rem Configuration
rem ==============================
set "SLEEP_INTERVAL=30"

rem ==============================
rem UI
rem ==============================
echo ==========================================
echo  Keep Windows Awake (No Sleep / No Display Off)
echo ==========================================
echo.
echo Script is running...
echo Keep this window open to stay awake.
echo Press Ctrl+C to stop.
echo.

rem ==============================
rem Run PowerShell controller
rem ==============================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0AutoActiveWindows.ps1" -SleepInterval %SLEEP_INTERVAL%

endlocal
