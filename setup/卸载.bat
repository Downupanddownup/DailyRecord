@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0DailyRecordShortcut.ps1" -Uninstall %*
pause
