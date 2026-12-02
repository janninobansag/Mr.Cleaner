param(
    [string]$UserTempPath = $env:TEMP,
    [string]$WindowsRootPath = $env:SystemRoot
)

$ErrorActionPreference = 'Stop'

$script:interactive = $false
try { $script:interactive = -not [Console]::IsOutputRedirected } catch { }
$script:clock = [Diagnostics.Stopwatch]::StartNew()
$script:lastFrame = -1000
$script:frameNumber = 0
$script:removed = 0
$script:failed = 0
$script:links = 0
$script:currentLabel = ''

function Write-CleanerLine {
    param([string]$Message, [ConsoleColor]$Color = [ConsoleColor]::Gray)
    if ($script:interactive) {
        Write-Host $Message -ForegroundColor $Color
    } else {
        Write-Output $Message
    }
}

function Show-CleanerProgress {
    param([switch]$Force)
    if (-not $script:interactive) { return }
    if (-not $Force -and ($script:clock.ElapsedMilliseconds - $script:lastFrame) -lt 80) { return }

    $frames = @('|', '/', '-', '\')
    $frame = $frames[$script:frameNumber % $frames.Count]
    $script:frameNumber++
    $script:lastFrame = $script:clock.ElapsedMilliseconds
    $line = "  [$frame] $($script:currentLabel)  |  $($script:removed) removed"
    $originalColor = [Console]::ForegroundColor
    try {
        [Console]::ForegroundColor = [ConsoleColor]::Cyan
        [Console]::Write("`r" + $line.PadRight(72))
    } finally {
        [Console]::ForegroundColor = $originalColor
    }
}

function Clear-CleanerProgress {
    if ($script:interactive) {
        [Console]::Write("`r" + (' ' * 72) + "`r")
    }
}

function Remove-CleanerItem {
    param([System.IO.FileSystemInfo]$Item)

    Show-CleanerProgress
    try {
        $Item.Refresh()
        if (-not $Item.Exists) { return }
        $attributes = $Item.Attributes
    } catch {
        $script:failed++
        return
    }

    if (($attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
        $script:links++
        return
    }

    if ($Item -is [IO.DirectoryInfo]) {
        try {
            $children = @(Get-ChildItem -LiteralPath $Item.FullName -Force -ErrorAction Stop)
        } catch {
            $script:failed++
            return
        }
        foreach ($child in $children) {
            Remove-CleanerItem -Item $child
        }
    }

    try {
        if ($Item -is [IO.DirectoryInfo]) {
            [IO.Directory]::Delete($Item.FullName, $false)
        } else {
            Remove-Item -LiteralPath $Item.FullName -Force -ErrorAction Stop
        }
        $script:removed++
    } catch {
        $script:failed++
    }
    Show-CleanerProgress
}

Write-CleanerLine ''
Write-CleanerLine '  +------------------------------------------+' DarkCyan
Write-CleanerLine '  |     *  M R . C L E A N   /   TEMP SWEEP  |' Cyan
Write-CleanerLine '  +------------------------------------------+' DarkCyan
Write-CleanerLine '       A quick sweep through temporary files' Gray
Write-CleanerLine ''

$windowsTemp = ''
$prefetch = ''
if (-not [string]::IsNullOrWhiteSpace($WindowsRootPath)) {
    $windowsTemp = Join-Path $WindowsRootPath 'Temp'
    $prefetch = Join-Path $WindowsRootPath 'Prefetch'
}
$stages = @(
    @{ Label = 'User Temp'; Path = $UserTempPath }
    @{ Label = 'Windows Temp'; Path = $windowsTemp }
    @{ Label = 'Prefetch'; Path = $prefetch }
)
$totalRemoved = 0
$partialStages = 0
$skippedStages = 0

for ($index = 0; $index -lt $stages.Count; $index++) {
    $stage = $stages[$index]
    $script:currentLabel = $stage.Label
    $script:removed = 0
    $script:failed = 0
    $script:links = 0
    Write-CleanerLine ("  [{0}/3] {1}" -f ($index + 1), $stage.Label.ToUpperInvariant()) Cyan

    $path = $stage.Path
    if ([string]::IsNullOrWhiteSpace($path) -or -not [IO.Path]::IsPathRooted($path)) {
        Write-CleanerLine '       SKIPPED - invalid folder path' DarkYellow
        $skippedStages++
        continue
    }
    try {
        $path = [IO.Path]::GetFullPath($path)
        $root = [IO.Path]::GetPathRoot($path)
        if ($path.TrimEnd([char]'\') -ieq $root.TrimEnd([char]'\')) {
            Write-CleanerLine '       SKIPPED - refusing to clean a drive root' DarkYellow
            $skippedStages++
            continue
        }
        $folder = Get-Item -LiteralPath $path -Force -ErrorAction Stop
        if (-not $folder.PSIsContainer -or ($folder.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
            Write-CleanerLine '       SKIPPED - unsafe folder target' DarkYellow
            $skippedStages++
            continue
        }
        $items = @(Get-ChildItem -LiteralPath $path -Force -ErrorAction Stop)
    } catch [System.Management.Automation.ItemNotFoundException] {
        Write-CleanerLine '       SKIPPED - folder not found' DarkYellow
        $skippedStages++
        continue
    } catch {
        Write-CleanerLine '       SKIPPED - folder could not be opened' DarkYellow
        $skippedStages++
        continue
    }

    if ($items.Count -eq 0) {
        Write-CleanerLine '       CLEAN - already empty' Green
        continue
    }

    Show-CleanerProgress -Force
    foreach ($item in $items) {
        Remove-CleanerItem -Item $item
    }
    Clear-CleanerProgress
    $totalRemoved += $script:removed

    if ($script:failed -gt 0 -or $script:links -gt 0) {
        Write-CleanerLine ("       PARTIAL - {0} removed; some locked, protected, or linked items remain" -f $script:removed) Yellow
        $partialStages++
    } else {
        Write-CleanerLine ("       DONE - {0} items removed" -f $script:removed) Green
    }
}

Write-CleanerLine ''
Write-CleanerLine ("  SWEEP COMPLETE  |  {0} items removed" -f $totalRemoved) Cyan
if ($partialStages -gt 0) {
    Write-CleanerLine '  Some items may remain. Run as administrator for Windows folders.' Yellow
}
if ($skippedStages -gt 0) {
    Write-CleanerLine '  Some folders were skipped; see the results above.' Yellow
}
Write-CleanerLine ''
