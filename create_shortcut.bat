@echo off
setlocal
set "CLEANER_DIR=%~dp0"
set "CLEANER_FILES=%CLEANER_DIR%files\"

rem The downloaded ZIP keeps app files in files\; a source checkout keeps them here.
if not exist "%CLEANER_FILES%clean_temp.bat" set "CLEANER_FILES=%CLEANER_DIR%"

if not exist "%CLEANER_FILES%clean_temp.bat" (
    echo Cannot find clean_temp.bat in the files folder or next to this file.
    pause
    exit /b 1
)
if not exist "%CLEANER_FILES%cleaner.ico" (
    echo Cannot find cleaner.ico in the files folder or next to this file.
    pause
    exit /b 1
)

powershell.exe -NoProfile -Command "$shell = New-Object -ComObject WScript.Shell; $link = $shell.CreateShortcut((Join-Path $env:CLEANER_DIR 'Mr.Cleaner.lnk')); $link.TargetPath = Join-Path $env:CLEANER_FILES 'clean_temp.bat'; $link.WorkingDirectory = $env:CLEANER_FILES; $link.IconLocation = (Join-Path $env:CLEANER_FILES 'cleaner.ico') + ',0'; $link.Description = 'Clean temporary files'; $link.Save()"
if errorlevel 1 (
    echo Could not create the shortcut.
    pause
    exit /b 1
)

echo Created Mr.Cleaner.lnk in this folder. You can copy it to your desktop.
pause
exit /b 0
