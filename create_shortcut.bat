@echo off
setlocal
set "CLEANER_DIR=%~dp0"

if not exist "%CLEANER_DIR%clean_temp.bat" (
    echo Cannot find clean_temp.bat next to this file.
    pause
    exit /b 1
)
if not exist "%CLEANER_DIR%cleaner.ico" (
    echo Cannot find cleaner.ico next to this file.
    pause
    exit /b 1
)

powershell.exe -NoProfile -Command "$shell = New-Object -ComObject WScript.Shell; $link = $shell.CreateShortcut((Join-Path $env:CLEANER_DIR 'Mr.Cleaner.lnk')); $link.TargetPath = Join-Path $env:CLEANER_DIR 'clean_temp.bat'; $link.WorkingDirectory = $env:CLEANER_DIR; $link.IconLocation = (Join-Path $env:CLEANER_DIR 'cleaner.ico') + ',0'; $link.Description = 'Clean temporary files'; $link.Save()"
if errorlevel 1 (
    echo Could not create the shortcut.
    pause
    exit /b 1
)

echo Created Mr.Cleaner.lnk in this folder. You can copy it to your desktop.
pause
exit /b 0
