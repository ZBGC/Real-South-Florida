# Install.ps1 - started by Install.bat. Opens the window with Install, Update and Uninstall.
# Without the window:  Install.bat -Text        (add -Uninstall to remove the mod, -RunnerDir "C:\path\to\VODKA" to name the folder,
#                                                -IncludeRadio for the experimental radio stations of the packs that have them)
[CmdletBinding()]
param([string]$RunnerDir, [switch]$Uninstall, [switch]$IncludeRadio, [switch]$Text, [switch]$Pause)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot.TrimEnd('\')
. (Join-Path $root 'installer\engine.ps1')
$setup = Get-Setup $root

if (-not ($Text -or $RunnerDir -or $Uninstall -or $IncludeRadio)) {
    try { . (Join-Path $root 'installer\window.ps1'); Show-SetupWindow $root $setup; exit 0 }
    catch {
        # No window on this PC: do the same in a console
        Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$root\Install.ps1`" -Text -Pause"; exit 0
    }
}

$code = 0
try {
    $target = Find-ViseDir $RunnerDir
    if (-not $target -and $RunnerDir) { throw "There is no vise_core.dll in $RunnerDir. Name the folder that has vise_core.dll." }
    if (-not $target) {
        $target = Find-ViseDir (Read-Host 'Enter the folder of your launcher that has vise_core.dll (VODKA, Tequila, LarpMoreBetter, larp)')
        if (-not $target) { throw 'There is no vise_core.dll in that folder. Install VISE 0.9.5 or newer first.' }
    }
    Write-Host "$($setup.title) $($setup.version)" -ForegroundColor Cyan
    Write-Host "$(if ($Uninstall) { 'Removing from' } else { 'Installing into' }) $target"
    $S = New-SetupState $root $setup $target $(if ($Uninstall) { '' } else { Find-GameDir $target }) ([bool]$IncludeRadio) ([bool]$Uninstall)
    $run = Start-Setup $S; $said = ''
    while (-not $S.Finished -and -not $run.Handle.IsCompleted) {
        $pc = [int](100 * (Get-SetupProgress $S)); Write-Progress -Activity $setup.title -Status "$($S.Step) ($pc %)" -PercentComplete $pc
        if ($S.Step -ne $said) { $said = $S.Step; Write-Host "$said ..." }
        Start-Sleep -Milliseconds 200
    }
    Write-Progress -Activity $setup.title -Completed
    if (-not $S.Finished) { throw "The installer stopped: $($run.Shell.Streams.Error | Select-Object -First 1)" }
    foreach ($n in $S.Notes) { Write-Host "NOTE: $n" -ForegroundColor Yellow }
    if ($S.Error) { throw $S.Error }
    Write-Host $(if ($Uninstall) { "$($setup.title) is removed." } else { $setup.done }) -ForegroundColor Green
} catch { Write-Host $_.Exception.Message -ForegroundColor Red; $code = 1 }
if ($Pause) { [void](Read-Host 'Press Enter to close') }
exit $code
