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

## Run it

1. Click the download button above to save `Mr.Clean.zip`, then extract it and keep its files together.
2. Double-click `clean_temp.bat` to clean the folders you can access.
3. To include protected items in Windows Temp and Prefetch, right-click `clean_temp.bat` and choose **Run as administrator**.

## Use the custom icon

Windows does not let a `.bat` file carry its own icon. Double-click `create_shortcut.bat` to create `Mr.Cleaner.lnk` beside it. The shortcut opens `clean_temp.bat` and displays `cleaner.ico`. You can copy the shortcut to your desktop. If you move the project folder later, run `create_shortcut.bat` again so the shortcut points to the new location.

## Files

- `clean_temp.bat` — cleans `%TEMP%`, `%SystemRoot%\Temp`, and `%SystemRoot%\Prefetch`.
- `cleaner.ico` — the Windows icon, with sizes from 16 to 256 pixels.
- `cleaner.png` — the full-size artwork and README preview.
- `download-button.svg` — the README download graphic.
- `create_shortcut.bat` — makes the icon-bearing shortcut.
- `Mr.Clean.zip` — the ready-to-download package linked by the button above.

For unattended runs, use `clean_temp.bat /quiet` to skip the final pause.
