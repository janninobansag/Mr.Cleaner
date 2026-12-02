@echo off
setlocal DisableDelayedExpansion
title Windows Temp Cleaner

echo Cleaning temporary files. Files in use or protected by Windows may remain.
echo.

call :CleanFolder "%TEMP%" "Your Temp folder"
call :CleanFolder "%SystemRoot%\Temp" "Windows Temp"
call :CleanFolder "%SystemRoot%\Prefetch" "Windows Prefetch"

echo.
echo Cleanup finished.
echo For Windows Temp and Prefetch, run this file as administrator if access was denied.
if /i not "%~1"=="/quiet" pause
exit /b 0

:CleanFolder
set "target=%~1"
set "label=%~2"

if not defined target (
    echo Skipping %label%: folder path is empty.
    exit /b
)
if not exist "%target%\" (
    echo Skipping %label%: folder does not exist.
    exit /b
)

rem Never clean a drive root if an environment variable is misconfigured.
for %%P in ("%target%") do if /i "%%~fP"=="%%~dP\" (
    echo Skipping %label%: refusing to clean a drive root.
    exit /b
)

echo Cleaning %label%: "%target%"
rem Remove subfolders first, then files directly inside the target folder.
for /d %%D in ("%target%\*") do rd /s /q "%%~fD" 2>nul
del /f /q /a "%target%\*" >nul 2>&1
echo Finished %label%.
exit /b
