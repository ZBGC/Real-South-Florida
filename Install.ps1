# Install.ps1 - Installs Real South Florida v1.7.0 (312 Place/Road Labels via 1,024-slot VISE::_SET_TEXT_LABEL + Auto 10-Language i18n + 10 Native .dgtex Map Blips + The Big W v1.1.0).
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

function Ensure-ViseTextStoreConfig([string]$viseDir) {
    $iniPath = Join-Path $viseDir 'vise.ini'
    $lines = New-Object System.Collections.Generic.List[string]
    if (Test-Path -LiteralPath $iniPath) { foreach ($ln in (Get-Content -LiteralPath $iniPath)) { [void]$lines.Add([string]$ln) } } else { [void]$lines.Add('[vise]') }
    $inVise = $false; $viseEnd = -1; $hasMax = $false; $hasKib = $false; $changed = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $t = $lines[$i].Trim()
        if ($t -match '^\[(.+)\]$') {
            if ($inVise) { $viseEnd = $i; break }
            if ($Matches[1].ToLower() -eq 'vise') { $inVise = $true }
        } elseif ($inVise) {
            if ($t -match '^text_label_max_overrides\s*=\s*(\d+)') {
                $hasMax = $true
                if ([int]$Matches[1] -lt 1024) { $lines[$i] = 'text_label_max_overrides = 1024'; $changed = $true }
            } elseif ($t -match '^text_label_store_kib\s*=\s*(\d+)') {
                $hasKib = $true
                if ([int]$Matches[1] -lt 1024) { $lines[$i] = 'text_label_store_kib = 1024'; $changed = $true }
            }
        }
    }
    if (-not $inVise) {
        $lines.Insert(0, '[vise]'); $viseEnd = 1; $changed = $true
    } elseif ($viseEnd -lt 0) {
        $viseEnd = $lines.Count
    }
    if (-not $hasKib) { $lines.Insert($viseEnd, 'text_label_store_kib = 1024'); $changed = $true }
    if (-not $hasMax) { $lines.Insert($viseEnd, 'text_label_max_overrides = 1024'); $changed = $true }
    if ($changed) {
        [System.IO.File]::WriteAllLines($iniPath, $lines, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host '  [OK] Configured vise.ini [vise]: text_label_max_overrides = 1024, text_label_store_kib = 1024' -ForegroundColor Cyan
    }
}

function Ensure-TtdbJunction([string]$viseDir) {
    $runnerTtdb = Join-Path $viseDir 'data\ttdb'
    $siblingTtdb = Join-Path (Split-Path -Parent $viseDir) 'game\data\ttdb'
    if ((Test-Path -LiteralPath $runnerTtdb) -or (Test-Path -LiteralPath $siblingTtdb)) { return }
    $gameDir = $null
    $vodkaCfg = Join-Path $env:APPDATA 'app.skuza.vodka\launcher-config.json'
    if (Test-Path -LiteralPath $vodkaCfg) {
        try { $gameDir = (Get-Content -LiteralPath $vodkaCfg -Raw | ConvertFrom-Json).paths.gameDir } catch {}
    }
    if (-not $gameDir -and (Test-Path 'C:\Games\Grand Theft Auto VI\game\data\ttdb')) { $gameDir = 'C:\Games\Grand Theft Auto VI\game' }
    if ($gameDir -and (Test-Path -LiteralPath (Join-Path $gameDir 'data\ttdb'))) {
        New-Item -ItemType Directory -Force -Path (Join-Path $viseDir 'data') | Out-Null
        cmd /c "mklink /J `"$runnerTtdb`" `"$(Join-Path $gameDir 'data\ttdb')`"" | Out-Null
        Write-Host "  [OK] Linked data\ttdb junction for vise-textures.asi" -ForegroundColor Cyan
    }
}

$target = Find-ViseDir $RunnerDir
if (-not $target) {
    $inputDir = Read-Host 'Enter your VISE / VODKA runner folder (the folder with vodka.exe and vise_core.dll)'
    $target = Find-ViseDir $inputDir
    if (-not $target) { throw 'Could not find vise_core.dll and plugins\vise-luau.asi in that folder. Install VISE 0.9.5+ first.' }
}

Write-Host "Installing Real South Florida v1.7.0 (312 Place/Road Labels + Auto 10-Language i18n + Real Logo Pins + The Big W v1.1.0) into: $target" -ForegroundColor Cyan

# 1. Install Luau scripts
$scriptsDir = Join-Path $target 'scripts'
$libDir = Join-Path $scriptsDir 'lib'
New-Item -ItemType Directory -Force -Path $scriptsDir, $libDir | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'bin\scripts\real_south_florida.luau') -Destination (Join-Path $scriptsDir 'real_south_florida.luau') -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'bin\scripts\lib\real_south_florida_places.luau') -Destination (Join-Path $libDir 'real_south_florida_places.luau') -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'bin\scripts\lib\real_south_florida_i18n.luau') -Destination (Join-Path $libDir 'real_south_florida_i18n.luau') -Force

# Map pin pictures (E11EVEN, Club Space, Kaseya Center, Hard Rock Stadium)
$iconDst = Join-Path $scriptsDir 'real_south_florida_icons'
New-Item -ItemType Directory -Force -Path $iconDst | Out-Null
Copy-Item -Path (Join-Path $PSScriptRoot 'bin\scripts\real_south_florida_icons\*') -Destination $iconDst -Force
Write-Host '  [OK] Installed map pin logos' -ForegroundColor Green

# Remove legacy picture_bind PNG folder (blips now stream natively as .dgtex with 0 picture_bind slots!)
$oldBlips = Join-Path $scriptsDir 'real_south_florida_blips'
if (Test-Path -LiteralPath $oldBlips) { Remove-Item -LiteralPath $oldBlips -Recurse -Force }

# The Big W, the beach bar. The main script goes last, so a running game never loads it before its parts are there.
$bigwModels = Join-Path $target 'mods\stream\addon'
New-Item -ItemType Directory -Force -Path (Join-Path $scriptsDir 'big_w\music'), $bigwModels | Out-Null
Copy-Item -Path (Join-Path $PSScriptRoot 'bin\mods\stream\addon\bigw_*') -Destination $bigwModels -Force
Copy-Item -Path (Join-Path $PSScriptRoot 'bin\scripts\big_w\*') -Destination (Join-Path $scriptsDir 'big_w') -Recurse -Force
Copy-Item -Path (Join-Path $PSScriptRoot 'bin\scripts\lib\big_w_*.luau') -Destination $libDir -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'bin\scripts\the_big_w.luau') -Destination $scriptsDir -Force
Write-Host '  [OK] Installed The Big W, the Fort Lauderdale beach bar' -ForegroundColor Green
if (-not (Test-Path -LiteralPath (Join-Path $target 'plugins\vise-vfs.asi'))) {
    Write-Host '  NOTE: plugins\vise-vfs.asi is missing, so custom models and road signs cannot load.' -ForegroundColor Yellow
}

# 2. Install 10 native .dgtex custom map blips
$blipSrc = Join-Path $PSScriptRoot 'bin\mods\textures\real-south-florida'
$blipDst = Join-Path $target 'mods\textures\real-south-florida'
if (Test-Path -LiteralPath $blipDst) { Remove-Item -LiteralPath $blipDst -Recurse -Force }
New-Item -ItemType Directory -Force -Path $blipDst | Out-Null
Copy-Item -Path (Join-Path $blipSrc '*') -Destination $blipDst -Recurse -Force
$bCnt = (Get-ChildItem -Path $blipDst -Recurse -Filter '*.dgtex').Count
Write-Host "  [OK] Installed $bCnt native .dgtex custom Miami map blips (0 picture_bind slots used!)" -ForegroundColor Green

# 3. Configure vise.ini for 1,024-slot dedicated VISE::_SET_TEXT_LABEL store & ensure data\ttdb junction
Ensure-ViseTextStoreConfig $target
Ensure-TtdbJunction $target

$oldMod = Join-Path $target 'mods\RealPlaces_BySFXenzo.asi'
if (Test-Path -LiteralPath $oldMod) {
    Write-Host ''
    Write-Host 'NOTE: mods\RealPlaces_BySFXenzo.asi was detected. Disable or remove it so it does not conflict.' -ForegroundColor Yellow
}

Write-Host 'Done! Start GTA VI and check vise.log for "[RealSouthFlorida] v1.6.0 loaded: 312 text label(s) overridden (312 native, 0 gameui, 0 failed)".' -ForegroundColor Green
