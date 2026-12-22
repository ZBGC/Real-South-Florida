# Install.ps1 - Installs Real South Florida v1.0.0 into a VISE 0.9.5+ runner folder (VODKA / larp / VIctory).
[CmdletBinding()]
param([string]$RunnerDir)
$ErrorActionPreference = 'Stop'

function Find-ViseDir([string]$hint) {
    $candidates = @()
    if ($hint) { $candidates += $hint }
    $vodkaCfg = Join-Path $env:APPDATA 'app.skuza.vodka\launcher-config.json'
    if (Test-Path -LiteralPath $vodkaCfg) {
        try {
            $exe = (Get-Content -LiteralPath $vodkaCfg -Raw | ConvertFrom-Json).paths.larpExe
            if ($exe) { $candidates += (Split-Path -Parent $exe) }
        } catch {}
    }
    $candidates += (Join-Path $env:LOCALAPPDATA 'VODKA')
    foreach ($c in $candidates) {
        if (-not $c) { continue }
        foreach ($d in @($c, (Join-Path $c 'bin'))) {
            if ((Test-Path -LiteralPath (Join-Path $d 'vise_core.dll')) -and (Test-Path -LiteralPath (Join-Path $d 'plugins\vise-luau.asi'))) {
                return (Resolve-Path -LiteralPath $d).Path
            }
        }
    }
    return $null
}

$target = Find-ViseDir $RunnerDir
if (-not $target) {
    $inputDir = Read-Host 'Enter your VISE / VODKA runner folder (the folder with vodka.exe and vise_core.dll)'
    $target = Find-ViseDir $inputDir
    if (-not $target) {
        throw 'Could not find vise_core.dll and plugins\vise-luau.asi in that folder. Install VISE 0.9.5+ first.'
    }
}

Write-Host "Installing Real South Florida v1.3.0 (302 Place/Road Labels + 10 Custom Miami Map Blips) into: $target"
$scriptsDir = Join-Path $target 'scripts'
$libDir = Join-Path $scriptsDir 'lib'
$blipsDir = Join-Path $scriptsDir 'real_south_florida_blips'
New-Item -ItemType Directory -Force -Path $scriptsDir, $libDir, $blipsDir | Out-Null

Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'bin\scripts\real_south_florida.luau') -Destination (Join-Path $scriptsDir 'real_south_florida.luau') -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'bin\scripts\lib\real_south_florida_places.luau') -Destination (Join-Path $libDir 'real_south_florida_places.luau') -Force
Copy-Item -Path (Join-Path $PSScriptRoot 'bin\scripts\real_south_florida_blips\*.png') -Destination $blipsDir -Force

$oldMod = Join-Path $target 'mods\RealPlaces_BySFXenzo.asi'
if (Test-Path -LiteralPath $oldMod) {
    Write-Host ''
    Write-Host 'NOTE: mods\RealPlaces_BySFXenzo.asi was detected.' -ForegroundColor Yellow
    Write-Host 'Disable or remove it (or set enabled=0 in RealPlaces_BySFXenzo.ini) so it does not conflict.' -ForegroundColor Yellow
}

Write-Host 'Done! Start GTA VI and check vise.log for "[RealSouthFlorida] v1.3.0 loaded" and "custom map blips bound".' -ForegroundColor Green
