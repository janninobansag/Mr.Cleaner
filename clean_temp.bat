@echo off
setlocal DisableDelayedExpansion
title Mr.Clean - Temp Cleaner

if not exist "%~dp0cleaner_ui.ps1" (
    echo Cannot find cleaner_ui.ps1 next to this batch file.
    if /i not "%~1"=="/quiet" pause
    exit /b 1
)

if /i "%~1"=="/quiet" (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0cleaner_ui.ps1" -Quiet
) else (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0cleaner_ui.ps1"
)
exit /b %ERRORLEVEL%
