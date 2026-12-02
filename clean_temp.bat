@echo off
setlocal DisableDelayedExpansion
title Mr.Clean - Temp Cleaner

if not exist "%~dp0cleaner_ui.ps1" (
    echo Cannot find cleaner_ui.ps1 next to this batch file.
    if /i not "%~1"=="/quiet" pause
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0cleaner_ui.ps1"
set "result=%ERRORLEVEL%"
if /i not "%~1"=="/quiet" pause
exit /b %result%
