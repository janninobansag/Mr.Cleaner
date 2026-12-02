param(
    [string]$UserTempPath = $env:TEMP,
    [string]$WindowsRootPath = $env:SystemRoot,
    [switch]$Quiet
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
$script:stageTotal = 0
$script:stageDone = 0

function Get-CleanerWidth {
    try { return [Math]::Max(1, [Console]::WindowWidth) } catch { return 80 }
}

function Get-CleanerPadding {
    param([int]$TextLength)
    $spaces = [Math]::Max(0, [Math]::Floor(((Get-CleanerWidth) - $TextLength) / 2))
    return (' ' * $spaces)
}

function Format-CleanerBoxLine {
    param([string]$Text, [int]$InnerWidth)
    $space = [Math]::Max(0, $InnerWidth - $Text.Length)
    $left = [Math]::Floor($space / 2)
    return ('|' + (' ' * $left) + $Text + (' ' * ($space - $left)) + '|')
}

function Get-CleanerItemNoun {
    param([int]$Count)
    if ($Count -eq 1) { return 'item' }
    return 'items'
}

function Write-CleanerLine {
    param([string]$Message, [ConsoleColor]$Color = [ConsoleColor]::Gray)
    if ($script:interactive) {
        Write-Host ((Get-CleanerPadding $Message.Length) + $Message) -ForegroundColor $Color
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
    $barWidth = [Math]::Min(16, [Math]::Max(4, (Get-CleanerWidth) - 28))
    $filled = [Math]::Floor($barWidth * $script:stageDone / $script:stageTotal)
    $bar = '[' + ('=' * $filled) + ('.' * ($barWidth - $filled)) + ']'
    $line = "[$frame] $bar $($script:stageDone)/$($script:stageTotal) checked"
    $originalColor = [Console]::ForegroundColor
    try {
        [Console]::ForegroundColor = [ConsoleColor]::Cyan
        [Console]::Write("`r" + (' ' * ((Get-CleanerWidth) - 1)) + "`r" + (Get-CleanerPadding $line.Length) + $line)
    } finally {
        [Console]::ForegroundColor = $originalColor
    }
}

function Clear-CleanerProgress {
    if ($script:interactive) {
        [Console]::Write("`r" + (' ' * ((Get-CleanerWidth) - 1)) + "`r")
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
$bannerWidth = [Math]::Min(54, (Get-CleanerWidth) - 4)
if ($bannerWidth -ge 28) {
    $border = '+' + ('=' * $bannerWidth) + '+'
    Write-CleanerLine $border DarkCyan
    Write-CleanerLine (Format-CleanerBoxLine 'M R . C L E A N' $bannerWidth) Cyan
    Write-CleanerLine (Format-CleanerBoxLine 'T E M P   S W E E P' $bannerWidth) Cyan
    Write-CleanerLine $border DarkCyan
} else {
    Write-CleanerLine 'MR.CLEAN / TEMP SWEEP' Cyan
}
Write-CleanerLine 'A quick sweep through temporary files' Gray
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
$divider = '-' * [Math]::Min(44, [Math]::Max(16, (Get-CleanerWidth) - 8))

for ($index = 0; $index -lt $stages.Count; $index++) {
    $stage = $stages[$index]
    $script:currentLabel = $stage.Label
    $script:removed = 0
    $script:failed = 0
    $script:links = 0
    Write-CleanerLine $divider DarkCyan
    Write-CleanerLine ("{0:00} / 03   {1}" -f ($index + 1), $stage.Label.ToUpperInvariant()) Cyan

    $path = $stage.Path
    if ([string]::IsNullOrWhiteSpace($path) -or -not [IO.Path]::IsPathRooted($path)) {
        Write-CleanerLine 'SKIPPED  /  invalid folder path' DarkYellow
        $skippedStages++
        continue
    }
    try {
        $path = [IO.Path]::GetFullPath($path)
        $root = [IO.Path]::GetPathRoot($path)
        if ($path.TrimEnd([char]'\') -ieq $root.TrimEnd([char]'\')) {
            Write-CleanerLine 'SKIPPED  /  refusing to clean a drive root' DarkYellow
            $skippedStages++
            continue
        }
        $folder = Get-Item -LiteralPath $path -Force -ErrorAction Stop
        if (-not $folder.PSIsContainer -or ($folder.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
            Write-CleanerLine 'SKIPPED  /  unsafe folder target' DarkYellow
            $skippedStages++
            continue
        }
        $items = @(Get-ChildItem -LiteralPath $path -Force -ErrorAction Stop)
    } catch [System.Management.Automation.ItemNotFoundException] {
        Write-CleanerLine 'SKIPPED  /  folder not found' DarkYellow
        $skippedStages++
        continue
    } catch {
        Write-CleanerLine 'SKIPPED  /  folder could not be opened' DarkYellow
        $skippedStages++
        continue
    }

    if ($items.Count -eq 0) {
        Write-CleanerLine 'CLEAN  /  already empty' Green
        continue
    }

    $script:stageTotal = $items.Count
    $script:stageDone = 0
    Show-CleanerProgress -Force
    foreach ($item in $items) {
        Remove-CleanerItem -Item $item
        $script:stageDone++
        Show-CleanerProgress
    }
    Clear-CleanerProgress
    $totalRemoved += $script:removed

    if ($script:failed -gt 0 -or $script:links -gt 0) {
        Write-CleanerLine ("PARTIAL  /  {0} {1} removed" -f $script:removed, (Get-CleanerItemNoun $script:removed)) Yellow
        Write-CleanerLine 'Locked, protected, or linked items remain' DarkYellow
        $partialStages++
    } else {
        Write-CleanerLine ("DONE  /  {0} {1} removed" -f $script:removed, (Get-CleanerItemNoun $script:removed)) Green
    }
}

Write-CleanerLine ''
Write-CleanerLine $divider DarkCyan
Write-CleanerLine ("SWEEP COMPLETE  /  {0} {1} removed" -f $totalRemoved, (Get-CleanerItemNoun $totalRemoved)) Cyan
if ($partialStages -gt 0) {
    Write-CleanerLine 'Some items remain locked or protected' Yellow
    Write-CleanerLine 'Run as administrator for system folders' Yellow
}
if ($skippedStages -gt 0) {
    Write-CleanerLine 'Some folders were skipped; see above' Yellow
}
Write-CleanerLine $divider DarkCyan
Write-CleanerLine ''
if (-not $Quiet -and $script:interactive) {
    Write-CleanerLine 'PRESS ANY KEY TO CLOSE' DarkGray
    [void][Console]::ReadKey($true)
}
