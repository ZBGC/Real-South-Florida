# Uninstall.ps1 - Removes Real South Florida from a VISE runner folder.
[CmdletBinding()]
param([string]$RunnerDir)
$ErrorActionPreference = 'Stop'

$target = $RunnerDir
if (-not $target) {
    $vodkaCfg = Join-Path $env:APPDATA 'app.skuza.vodka\launcher-config.json'
    if (Test-Path -LiteralPath $vodkaCfg) {
        try { $target = Split-Path -Parent (Get-Content -LiteralPath $vodkaCfg -Raw | ConvertFrom-Json).paths.larpExe } catch {}
    }
}
if (-not $target -or -not (Test-Path -LiteralPath $target)) {
    $target = Read-Host 'Enter your VISE / VODKA runner folder'
}

foreach ($rel in @('scripts\real_south_florida.luau', 'scripts\lib\real_south_florida_places.luau')) {
    $p = Join-Path $target $rel
    if (Test-Path -LiteralPath $p) {
        Remove-Item -LiteralPath $p -Force
        Write-Host "Removed $p"
    }
}
$blipsDir = Join-Path $target 'scripts\real_south_florida_blips'
if (Test-Path -LiteralPath $blipsDir) {
    Remove-Item -LiteralPath $blipsDir -Recurse -Force
    Write-Host "Removed $blipsDir"
}
Write-Host 'Uninstall complete.' -ForegroundColor Green
