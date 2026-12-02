# Mr.Cleaner

<p align="center">
  <img src="cleaner.png" alt="Mr.Cleaner logo" width="128" height="128">
</p>

<p align="center">
  <a href="https://github.com/janninobansag/Mr.Cleaner/raw/refs/heads/main/Mr.Clean.zip">
    <img src="download-button.svg" alt="Download Mr.Clean ZIP" width="320" height="75">
  </a>
</p>

A small Windows batch utility that clears the contents of your user Temp folder, Windows Temp, and Windows Prefetch. It leaves the folders themselves in place. Files in use or protected by Windows may remain.

The terminal shows a centered cyan display, an animated progress bar, and dancing ASCII cats when there is room. It then reports which folders were cleaned or skipped.

## Run it

1. Click the download button above to save `Mr.Clean.zip`, then extract it.
2. Open the extracted folder and double-click `create_shortcut.bat`. It creates `Mr.Cleaner.lnk` beside the README.
3. Double-click `Mr.Cleaner.lnk` to clean the folders you can access. To include protected items in Windows Temp and Prefetch, right-click the shortcut and choose **Run as administrator**.

## Use the custom icon

Windows does not let a `.bat` file carry its own icon. The shortcut opens `clean_temp.bat` and displays `cleaner.ico`. You can copy it to your desktop. If you move the extracted folder later, run `create_shortcut.bat` again so the shortcut points to the new location.

The ZIP keeps this README and `create_shortcut.bat` at the top level. The cleaner and artwork are inside `files/`.

## Files

- `clean_temp.bat` — cleans `%TEMP%`, `%SystemRoot%\Temp`, and `%SystemRoot%\Prefetch`.
- `cleaner_ui.ps1` — displays the animated status and performs the cleanup when the batch file runs.
- `cleaner.ico` — the Windows icon, with sizes from 16 to 256 pixels.
- `cleaner.png` — the full-size artwork and README preview.
- `download-button.svg` — the README download graphic.
- `create_shortcut.bat` — makes the icon-bearing shortcut.
- `Mr.Clean.zip` — the ready-to-download package linked by the button above.

For unattended runs, use `clean_temp.bat /quiet` to skip the final pause.
