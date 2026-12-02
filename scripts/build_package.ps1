$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$archivePath = Join-Path $repo 'Mr.Clean.zip'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$readme = [IO.File]::ReadAllText((Join-Path $repo 'README.md'))
if (-not $readme.Contains('src="cleaner.png"') -or -not $readme.Contains('src="download-button.svg"')) {
    throw 'README image paths changed; update the package path replacements.'
}
$readme = $readme.Replace('src="cleaner.png"', 'src="files/cleaner.png"')
$readme = $readme.Replace('src="download-button.svg"', 'src="files/download-button.svg"')

if (Test-Path -LiteralPath $archivePath) {
    Remove-Item -LiteralPath $archivePath -Force
}

$archive = [IO.Compression.ZipFile]::Open($archivePath, [IO.Compression.ZipArchiveMode]::Create)
try {
    $entry = $archive.CreateEntry('README.md', [IO.Compression.CompressionLevel]::Optimal)
    $writer = [IO.StreamWriter]::new($entry.Open(), [Text.UTF8Encoding]::new($false))
    try {
        $writer.Write($readme)
    } finally {
        $writer.Dispose()
    }

    $files = @(
        @{ Source = 'create_shortcut.bat'; Destination = 'create_shortcut.bat' }
        @{ Source = 'clean_temp.bat'; Destination = 'files/clean_temp.bat' }
        @{ Source = 'cleaner_ui.ps1'; Destination = 'files/cleaner_ui.ps1' }
        @{ Source = 'cleaner.ico'; Destination = 'files/cleaner.ico' }
        @{ Source = 'cleaner.png'; Destination = 'files/cleaner.png' }
        @{ Source = 'download-button.svg'; Destination = 'files/download-button.svg' }
    )
    foreach ($file in $files) {
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $archive,
            (Join-Path $repo $file.Source),
            $file.Destination,
            [IO.Compression.CompressionLevel]::Optimal
        ) | Out-Null
    }
} finally {
    $archive.Dispose()
}

Write-Output "Built $archivePath"
