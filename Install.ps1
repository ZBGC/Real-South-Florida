# Install.ps1 - started by Install.bat. Opens the window with Install, Update and Uninstall.
# Without the window:  Install.bat -Text        (add -Uninstall to remove the mod, -RunnerDir "C:\path\to\VODKA" to name the folder,
#                                                -SkipParts cars,far to skip parts, -SkipVehicleNames to keep another car pack's names,
#                                                -IncludeRadio for the experimental radio stations of the packs that have them,
#                                                -Lang auto|en|zh to pick the installer language and vehicle-name Config.language)
[CmdletBinding()]
param([string]$RunnerDir, [switch]$Uninstall, [switch]$IncludeRadio, [string[]]$SkipParts, [switch]$SkipVehicleNames, [switch]$Text, [switch]$Pause, [ValidateSet('auto', 'en', 'zh')] [string]$Lang = 'auto')
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot.TrimEnd('\')
. (Join-Path $root 'installer\engine.ps1')
$setup = Get-Setup $root

if (-not ($Text -or $RunnerDir -or $Uninstall -or $IncludeRadio -or $SkipParts -or $SkipVehicleNames)) {
    $initLang = if ($PSBoundParameters.ContainsKey('Lang')) { $Lang } else { '' }
    try { . (Join-Path $root 'installer\window.ps1'); Show-SetupWindow $root $setup $initLang; exit 0 }
    catch {
        # No window on this PC: do the same in a console
        $extra = if ($PSBoundParameters.ContainsKey('Lang')) { " -Lang $Lang" } else { '' }
        Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$root\Install.ps1`" -Text -Pause$extra"; exit 0
    }
}

$code = 0
$uiLang = Get-UiLanguage $Lang
try {
    $target = Find-ViseDir $RunnerDir
    if (-not $target -and $RunnerDir) { throw "There is no vise_core.dll in $RunnerDir. Name the folder that has vise_core.dll." }
    if (-not $target) {
        $target = Find-ViseDir (Read-Host (Convert-LangText 'Enter the folder of your launcher that has vise_core.dll (VODKA, Tequila, LarpMoreBetter, larp)' $uiLang))
        if (-not $target) { throw 'There is no vise_core.dll in that folder. Install VISE 1.0.0 or newer first.' }
    }
    $prefs = Get-Prefs $target
    $cfgLang = if ($PSBoundParameters.ContainsKey('Lang')) { $Lang } else { [string]$prefs.language }
    $uiLang = Get-UiLanguage $cfgLang
    $disabled = if ($PSBoundParameters.ContainsKey('SkipParts')) { @($SkipParts | ForEach-Object { $_ -split ',' } | Where-Object { $_ }) } else { @($prefs.disabled_parts) }
    $skipVeh = if ($PSBoundParameters.ContainsKey('SkipVehicleNames')) { [bool]$SkipVehicleNames } else { [bool]$prefs.skip_vehicle_names }
    Write-Host "$($setup.title) $($setup.version)" -ForegroundColor Cyan
    Write-Host (Convert-LangText "$(if ($Uninstall) { 'Removing from' } else { 'Installing into' }) $target" $uiLang)
    if (-not $Uninstall -and ($disabled.Count -or $skipVeh)) { Write-Host (Convert-LangText ("Saved/selected options: skip parts=[{0}] skip_vehicle_names={1}" -f ($disabled -join ', '), $skipVeh) $uiLang) -ForegroundColor DarkGray }
    $S = New-SetupState $root $setup $target $(if ($Uninstall) { '' } else { Find-GameDir $target }) ([bool]$IncludeRadio) ([bool]$Uninstall) $disabled $skipVeh -lang $uiLang -cfgLang $cfgLang
    $run = Start-Setup $S; $said = ''
    while (-not $S.Finished -and -not $run.Handle.IsCompleted) {
        $pc = [int](100 * (Get-SetupProgress $S)); Write-Progress -Activity $setup.title -Status ((Convert-LangText $S.Step $uiLang) + " ($pc %)") -PercentComplete $pc
        if ($S.Step -ne $said) { $said = $S.Step; Write-Host ((Convert-LangText $said $uiLang) + " ...") }
        Start-Sleep -Milliseconds 200
    }
    Write-Progress -Activity $setup.title -Completed
    if (-not $S.Finished) { throw "The installer stopped: $($run.Shell.Streams.Error | Select-Object -First 1)" }
    foreach ($n in $S.Notes) { Write-Host ((Convert-LangText 'NOTE: ' $uiLang) + (Convert-LangText $n $uiLang)) -ForegroundColor Yellow }
    if ($S.Error) { throw $S.Error }
    Write-Host (Convert-LangText $(if ($Uninstall) { "$($setup.title) is removed." } else { $setup.done }) $uiLang) -ForegroundColor Green
} catch { Write-Host (Convert-LangText $_.Exception.Message $uiLang) -ForegroundColor Red; $code = 1 }
if ($Pause) { [void](Read-Host (Convert-LangText 'Press Enter to close' $uiLang)) }
exit $code
