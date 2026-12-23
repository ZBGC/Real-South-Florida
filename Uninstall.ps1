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

foreach ($rel in @('scripts\real_south_florida.luau', 'scripts\lib\real_south_florida_places.luau', 'scripts\lib\real_south_florida_i18n.luau')) {
    $p = Join-Path $target $rel
    if (Test-Path -LiteralPath $p) {
        Remove-Item -LiteralPath $p -Force
        Write-Host "Removed $p"
    }
}
foreach ($dirRel in @('scripts\real_south_florida_blips', 'scripts\real_south_florida_icons', 'mods\textures\real-south-florida')) {
    $d = Join-Path $target $dirRel
    if (Test-Path -LiteralPath $d) {
        Remove-Item -LiteralPath $d -Recurse -Force
        Write-Host "Removed $d"
    }
}
# Extra models and scripts
foreach ($rel in @('scripts\the_big_w.luau', 'scripts\lib\big_w_config.luau', 'scripts\lib\big_w_layout.luau',
        'scripts\big_w\patio_loop.wav', 'scripts\big_w\drink.wav', 'scripts\big_w\eat.wav', 'scripts\big_w\big_w_icon.png', 'scripts\big_w\music\README.txt')) {
    $p = Join-Path $target $rel
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force; Write-Host "Removed $p" }
}
foreach ($f in @(Get-ChildItem -Path (Join-Path $target 'mods\stream\addon\bigw_*') -ErrorAction SilentlyContinue)) {
    Remove-Item -LiteralPath $f.FullName -Force; Write-Host "Removed $($f.FullName)"
}
# Folders go only when they are empty, so your own music stays
foreach ($rel in @('scripts\big_w\music', 'scripts\big_w', 'mods\stream\addon')) {
    $d = Join-Path $target $rel
    if ((Test-Path -LiteralPath $d) -and -not (Get-ChildItem -LiteralPath $d -Force)) { Remove-Item -LiteralPath $d -Force }
}
Write-Host 'Uninstall complete.' -ForegroundColor Green
