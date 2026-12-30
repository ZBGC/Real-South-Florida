# engine.ps1 - the part of the installer that does the work. The window and the text mode both use it.
# It copies the mod into the folder of the launcher (VODKA, Tequila, LarpMoreBetter, larp) or takes it out again, and never touches a file of the game itself.

# What the launchers on this PC have saved about their folders. VODKA first, then Tequila and others with the same kind of file.
function Get-LauncherPaths {
    $files = @((Join-Path $env:APPDATA 'app.skuza.vodka\launcher-config.json'), (Join-Path $env:APPDATA 'app.tequila.launcher\launcher-config.json'))
    try { $files += @(Get-ChildItem -LiteralPath $env:APPDATA -Directory -Filter 'app.*' -ErrorAction Stop | ForEach-Object { Join-Path $_.FullName 'launcher-config.json' }) } catch {}
    foreach ($f in ($files | Select-Object -Unique)) {
        try { $p = (Get-Content -LiteralPath $f -Raw -ErrorAction Stop | ConvertFrom-Json).paths; if ($p) { $p } } catch {}
    }
}

# The folder with vise_core.dll, or nothing. A folder you name yourself is the only one that is looked at.
function Find-ViseDir([string]$hint) {
    $candidates = @()
    if ($hint) { $candidates += $hint }
    else {
        foreach ($p in @(Get-LauncherPaths)) { if ($p.larpExe) { try { $candidates += (Split-Path -Parent $p.larpExe) } catch {} } }
        $candidates += (Join-Path $env:LOCALAPPDATA 'VODKA')
        # the installer was extracted into the launcher's own folder
        $here = Split-Path -Parent $PSScriptRoot; $candidates += $here; $up = Split-Path -Parent $here; if ($up) { $candidates += $up }
    }
    foreach ($c in $candidates) {
        foreach ($d in @($c, (Join-Path $c 'bin'))) {
            if (Test-Path -LiteralPath (Join-Path $d 'vise_core.dll')) { return (Resolve-Path -LiteralPath $d).ProviderPath.TrimEnd('\') }
        }
    }
    return $null
}

# The picture loader looks for data\ttdb next to the launcher. Returns the game folder to link, '' when no link is needed, or $null when the game was not found.
function Find-GameDir([string]$target) {
    if ((Test-Path -LiteralPath (Join-Path $target 'data\ttdb')) -or (Test-Path -LiteralPath (Join-Path (Split-Path -Parent $target) 'game\data\ttdb'))) { return '' }
    $games = @()
    foreach ($d in @($target, (Split-Path -Parent $target))) {      # LarpMoreBetter writes the game folder into game-dir.txt
        if ($d) { try { $games += (Get-Content -LiteralPath (Join-Path $d 'game-dir.txt') -TotalCount 1 -ErrorAction Stop).Trim().Trim('"') } catch {} }
    }
    foreach ($p in @(Get-LauncherPaths)) { if ($p.gameDir) { $games += [string]$p.gameDir } }
    foreach ($g in ($games + 'C:\Games\Grand Theft Auto VI\game')) {
        if ($g -and (Test-Path -LiteralPath (Join-Path $g 'data\ttdb'))) { return $g }
    }
    return $null
}

# The game runs inside vodka.exe, tequila.exe, larp.exe ... Their launchers may stay open.
function Test-GameRunning {
    $names = 'vodka', 'tequila', 'larp', 'larpcity', 'larp-city', 'cnf-larp', 'victory', 'vesper', 'minixs'
    return [bool](Get-Process -Name $names -ErrorAction SilentlyContinue)
}

function Get-Setup([string]$root) {
    return ([System.IO.File]::ReadAllText((Join-Path $root 'installer\setup.json')) | ConvertFrom-Json)
}

# UI language: 'zh' or 'en'. With 'auto' Simplified Chinese Windows gets 'zh', everything else gets 'en'.
function Get-UiLanguage([string]$lang = 'auto') {
    if ($lang -eq 'zh') { return 'zh' }
    if ($lang -eq 'en') { return 'en' }
    $name = ''
    try { $name = [System.Globalization.CultureInfo]::CurrentUICulture.Name } catch {}
    if ($name -in @('zh', 'zh-CN', 'zh-SG') -or $name -like 'zh-Hans*') { return 'zh' }
    return 'en'
}

# Component display names in the installer window only. setup.json part ids and names stay untouched.
function Get-PartNameZh([string]$id) {
    $names = @{
        map = '地名、地图与城市标志'
        roads = '道路与城市路牌'
        stores = '商店、餐饮、银行与加油站'
        far = '远景路牌（远距离可见）'
        billboards = '广告牌'
        transit = 'Brightline 高铁与地铁'
        police = '警察与消防标识'
        trucks = '卡车与车牌'
        cars = '汽车车标'
        clothes = '服装、鞋子、饮料与零食'
        names = '车辆、武器与服装名称'
        iphone = 'iPhone 18 Pro'
        phone = '手机应用'
    }
    if ($names.ContainsKey($id)) { return [string]$names[$id] }
    return ''
}

# Display-layer translation: English strings in the engine, logs and install-log.txt stay unchanged.
# Anything not in the table falls back to its English text, and 'en' mode never changes a character.
function Convert-LangText([string]$text, [string]$lang = 'en') {
    if ($lang -ne 'zh' -or [string]::IsNullOrEmpty($text)) { return $text }
    if ($null -eq $script:zhTextMap) {
        $script:zhTextMap = @{
            'Getting ready' = '准备中'
            'Done' = '完成'
            'Removing' = '正在卸载'
            'Checking the download' = '正在检查文件完整性'
            'Removing old files' = '正在清理旧文件'
            'Copying' = '正在复制文件'
            'Settings' = '正在写入设置'
            'Getting the pictures ready' = '正在预热贴图（加快首次进游戏加载）'
            'Done. Start the game to see everything.' = '完成。启动游戏即可看到全部效果。'
            'Stopped.' = '已停止。'
            'Stopped before the end. The mod is only half installed until you run the installer again.' = '安装提前停止。模组目前只装了一半，请重新运行安装程序完成安装。'
            'Minimize' = '最小化'
            'Close window' = '关闭窗口'
            'Change' = '更改'
            'Choose the folder' = '选择文件夹'
            'Install' = '安装'
            'Update' = '更新'
            'Customize parts' = '自定义组件'
            'Uninstall' = '卸载'
            'Uncheck anything you want to leave out (remembered on future updates):' = '取消勾选不想安装的组件（以后更新时会自动记住这些选择）：'
            'Skip vehicle make/model names (keep gun & clothing names — for use with another car pack)' = '跳过车辆品牌/车型名（保留枪和服装名；用于搭配其他车包，开启后不再替换真实车名）'
            'Press Enter to close' = '按回车键关闭窗口'
            'NOTE: ' = '注意：'
            'Also changes the car names' = '同时设置车名语言（Config.language）'
            'VISE was not found on this PC.' = '未在这台电脑上找到 VISE。'
            'Choose the folder of your launcher (VODKA, Tequila, LarpMoreBetter or larp) that has vise_core.dll. If there is no vise_core.dll, install VISE 1.0.0 or newer first.' = '请选择带有 vise_core.dll 的启动器文件夹（VODKA、Tequila、LarpMoreBetter 或 larp）。如果还没有 vise_core.dll，请先安装 VISE 1.0.0 或更新版本。'
            'Choose the folder of your launcher (VODKA, Tequila, LarpMoreBetter or larp) that has vise_core.dll. If VISE is not installed yet, install it first.' = '请选择带有 vise_core.dll 的启动器文件夹（VODKA、Tequila、LarpMoreBetter 或 larp）。如果还没装 VISE，请先安装 VISE。'
            'Choose the folder of your launcher that has vise_core.dll (VODKA, Tequila, LarpMoreBetter, larp)' = '请选择包含 vise_core.dll 的启动器文件夹（VODKA、Tequila、LarpMoreBetter 或 larp）'
            'Enter the folder of your launcher that has vise_core.dll (VODKA, Tequila, LarpMoreBetter, larp)' = '请输入包含 vise_core.dll 的启动器文件夹路径（VODKA、Tequila、LarpMoreBetter 或 larp）'
            'That folder has no vise_core.dll.' = '该文件夹里没有 vise_core.dll。'
            'Not installed yet.' = '尚未安装。'
            'GTA VI is running. Close the game first.' = 'GTA VI 正在运行，请先关闭游戏。'
            'GTA VI is running. Close the game first, then try again.' = 'GTA VI 正在运行，请先关闭游戏，然后重试。'
            'Choose your GTA VI game folder (the one with the folder data inside)' = '请选择 GTA VI 游戏文件夹（里面有 data 文件夹的那个目录）'
            'It stopped without a reason. Look into install-log.txt, then try again.' = '安装意外中止（未给出原因）。请查看 install-log.txt 日志后重试。'
            'It could not be removed completely.' = '未能完全卸载。'
            'It could not be installed.' = '未能完成安装。'
            "This is not finished yet. If you stop now, the mod is only half installed until you run it again.`n`nStop anyway?" = "安装尚未完成。现在关闭的话，模组只装了一半，需要重新运行安装程序才能装完整。`n`n仍然要关闭吗？"
            'At least one part must stay selected. To remove everything, press Uninstall instead.' = '至少要保留一个组件被勾选。如果要全部移除，请点击“卸载”。'
            'The folder of the installer has a very long path. Extract the zip into a short one, such as C:\RealFlorida, and start Install.bat there.' = '安装包所在路径过长。请把 zip 解压到较短的路径（例如 C:\RealFlorida），然后在那个目录运行 Install.bat。'
            'The drive is full. Free some space, then press Install again.' = '磁盘已满。请清理出一些空间，然后重新点击“安装”。'
            'VISE is missing plugins\vise-vfs.asi, so the new signs, buildings and car badges will not show. Update VISE.' = 'VISE 缺少 plugins\vise-vfs.asi，新路牌、建筑模型和汽车车标将无法显示。请更新 VISE。'
            'VISE is missing plugins\vise-textures.asi, so the new pictures will not show. Update VISE.' = 'VISE 缺少 plugins\vise-textures.asi，新贴图将无法显示。请更新 VISE。'
            'VISE is missing plugins\vise-luau.asi, so the real names will not show. Update VISE.' = 'VISE 缺少 plugins\vise-luau.asi，真实名称将无法显示。请更新 VISE。'
            'The old mod mods\RealPlaces_BySFXenzo.asi is still there and can crash the game. Remove it.' = '旧模组 mods\RealPlaces_BySFXenzo.asi 仍在目录里，可能导致游戏崩溃，请删除它。'
            'The old mod mods\RealBrands_BySFXenzo.asi is still there and can crash the game. Remove it.' = '旧模组 mods\RealBrands_BySFXenzo.asi 仍在目录里，可能导致游戏崩溃，请删除它。'
            'Your launcher can also run the game as Native. New signs and car badges only load there with VISE 1.2.2 or newer. Update VISE, or start the Classic version.' = '你的启动器支持以 Native 模式运行游戏。在 Native 模式下，新路牌和车标需要 VISE 1.2.2 或更新版本才能加载。请升级 VISE，或使用 Classic（经典）模式启动。'
            'Your launcher is on drive G:. GTA VI keeps that drive letter for itself, so car badges, signs and shoes cannot load from there. Move the launcher folder to another drive, for example C: or D:.' = '你的启动器位于 G: 盘。GTA VI 会占用 G 盘盘符，导致车标、路牌和鞋子无法从该盘加载。请把启动器文件夹移到其他盘（例如 C: 或 D:）。'
            'The game folder was not found. If the pictures do not show, run this again and choose it.' = '未找到游戏目录。如果贴图没有显示，请重新运行安装程序并手动选择游戏目录。'
            'Your part choices were saved and will be remembered automatically on future updates.' = '你的组件勾选选择已保存，以后更新时会自动记住。'
            'Real Miami Radio is on. It is experimental: if the game crashes while loading, run Install.bat again to turn it off.' = 'Real Miami Radio 已开启（实验性功能）。如果游戏在加载时崩溃，请再次运行 Install.bat 将它关闭。'
            'Real Miami Radio was turned off, because it can crash the game while loading. Your music files are untouched.' = 'Real Miami Radio 已关闭（因为它可能导致游戏加载时崩溃）。你自己的音乐文件未受影响。'
            'There is no vise_core.dll in that folder. Install VISE 1.0.0 or newer first.' = '该文件夹中没有 vise_core.dll。请先安装 VISE 1.0.0 或更新版本。'
        }
        $script:zhTextRx = @(
            @{ r = '^Already installed\. This is version (.+)\.$'; t = '已安装（未记录版本号）。此安装包版本为 $1。' }
            @{ r = '^Version (.+) is installed, which is newer than this one\.$'; t = '已安装版本 $1，比此安装包版本更新。' }
            @{ r = '^Version (.+) is installed\. This is version (.+)\.$'; t = '已安装版本 $1，此安装包版本为 $2。' }
            @{ r = '^Version (.+) is installed\.$'; t = '已安装版本 $1。' }
            @{ r = '^Remove (.+) from the game\?$'; t = '确定要从游戏中卸载 $1 吗？' }
            @{ r = '^(.+) is removed\.$'; t = '$1 已卸载。' }
            @{ r = '^This path does not belong to the mod: (.+)$'; t = '此路径不属于本模组：$1' }
            @{ r = '^The download is not complete: ''(.+)'' has (\d+) of (\d+) files\. Extract the whole zip again, or download it again\.$'; t = '下载不完整：组件“$1”只有 $2 个文件（应有 $3 个）。请重新完整解压整个 zip，或重新下载。' }
            @{ r = '^Not enough space on drive (.+?) This needs ([\d.,]+) GB more\.$'; t = '磁盘 $1 剩余空间不足，还需要约 $2 GB。' }
            @{ r = '^This file did not arrive complete: (.+)$'; t = '文件写入后大小不一致：$1' }
            @{ r = '^This file is missing after copying: (.+)\. Your virus scanner may have blocked it\.$'; t = '复制完成后找不到文件：$1。可能是杀毒软件拦截了该文件。' }
            @{ r = '^Windows does not allow writing here: ([\s\S]*?\S)\s+Close the game and its launcher, then try again\. If it still fails, right-click Install\.bat and choose ''Run as administrator''\.$'; t = 'Windows 不允许写入此位置：$1。请关闭游戏和启动器后重试。如果仍然失败，请右键 Install.bat 选择“以管理员身份运行”。' }
            @{ r = '^A file is still in use: ([\s\S]*?\S)\s+Close the game and its launcher, then press Install again\.$'; t = '有文件正在被占用：$1。请关闭游戏和启动器，然后重新点击“安装”。' }
            @{ r = '^Your VISE is (.+)\. Versions before 1\.2\.1 can leave far buildings black and signs and car badges white\. Update VISE\.$'; t = '当前 VISE 版本为 $1。1.2.1 之前的版本可能导致远景建筑变黑、路牌和车标发白，请升级 VISE。' }
            @{ r = '^All your mods together have ([\d,]+) MB of pictures, exceeding VISE''s ([\d,]+) MB texture pool limit\. Update to VISE 1\.0\.0\+ or uncheck parts in Customize\.$'; t = '你所有模组加起来有 $1 MB 贴图，超过了 VISE 的 $2 MB 贴图池上限。请升级到 VISE 1.0.0+，或在“自定义组件”里取消勾选部分组件。' }
            @{ r = '^This version of LARP starts from its main folder and does not look into bin, so the game cannot see VISE or this mod there\. Install VISE into (.+) and then run Install\.bat again\.$'; t = '这个版本的 LARP 从主文件夹启动，不会读取 bin 子目录，因此游戏看不到那里的 VISE 和本模组。请把 VISE 安装到 $1，然后重新运行 Install.bat。' }
            @{ r = '^Your own radio songs are still in (.+)$'; t = '你自己添加的电台歌曲仍保留在 $1' }
            @{ r = '^Your custom scripts/lib/user_real_brands_vi\.luau was kept, so the car name language was not set automatically\. Set language = "(en|zh)" inside it, or delete it and install again\.$'; t = '已保留你自定义的 scripts/lib/user_real_brands_vi.luau，因此未自动修改车名语言。请手动在该文件里设置 language = "$1"，或删除该文件后重新安装。' }
            @{ r = '^There is no vise_core\.dll in (.+)\. Name the folder that has vise_core\.dll\.$'; t = '$1 中没有 vise_core.dll。请指定包含 vise_core.dll 的文件夹。' }
            @{ r = '^Installing into (.+)$'; t = '安装位置：$1' }
            @{ r = '^Removing from (.+)$'; t = '卸载位置：$1' }
            @{ r = '^Saved/selected options: skip parts=\[(.*)\] skip_vehicle_names=(.*)$'; t = '已保存/选择的选项：跳过组件=[$1]，跳过车辆名=$2' }
            @{ r = '^The installer stopped: (.+)$'; t = '安装程序中止：$1' }
        )
    }
    if ($script:zhTextMap.ContainsKey($text)) { return [string]$script:zhTextMap[$text] }
    foreach ($rule in $script:zhTextRx) {
        if ([regex]::IsMatch($text, $rule.r, [System.Text.RegularExpressions.RegexOptions]::Singleline)) {
            return [regex]::Replace($text, $rule.r, $rule.t, [System.Text.RegularExpressions.RegexOptions]::Singleline)
        }
    }
    return $text
}

# Translates a multi-line list (errors and notes), one line at a time, so messages never bleed into each other.
function Convert-LinesText([string]$text, [string]$lang = 'en') {
    if ($lang -ne 'zh' -or [string]::IsNullOrEmpty($text)) { return $text }
    return (($text -split "`r?`n" | ForEach-Object { Convert-LangText $_ $lang }) -join "`n")
}

# Which of these mods are installed, and in which version
function Get-Installed([string]$target) {
    $h = @{}; try { $j = [System.IO.File]::ReadAllText((Join-Path $target 'real-florida-setup.json')) | ConvertFrom-Json; foreach ($p in $j.PSObject.Properties) { $h[$p.Name] = [string]$p.Value } } catch {}
    return $h
}
function Set-Installed([string]$target, $setup, [string]$version) {
    $file = Join-Path $target 'real-florida-setup.json'; $h = Get-Installed $target
    if ($setup.whole) { $h = @{} }   # the big pack replaces the single mods
    if ($version) { $h[$setup.id] = $version } else { $h.Remove($setup.id) }
    if ($h.Count) { [System.IO.File]::WriteAllText($file, (ConvertTo-Json $h)) } elseif (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file -Force }
}

# Saved component choices in the launcher folder so every future Update remembers unchecked parts and vehicle-name toggle
function Get-Prefs([string]$target) {
    $res = @{ disabled_parts = @(); skip_vehicle_names = $false; language = 'auto' }
    if (-not $target) { return $res }
    try {
        $f = Join-Path $target 'real-florida-prefs.json'
        if (Test-Path -LiteralPath $f) {
            $j = [System.IO.File]::ReadAllText($f) | ConvertFrom-Json
            if ($j.disabled_parts) { $res.disabled_parts = @($j.disabled_parts | ForEach-Object { [string]$_ }) }
            if ($null -ne $j.skip_vehicle_names) { $res.skip_vehicle_names = [bool]$j.skip_vehicle_names }
            if (@('auto', 'en', 'zh') -contains [string]$j.language) { $res.language = [string]$j.language }
        }
    } catch {}
    return $res
}
function Set-Prefs([string]$target, [string[]]$disabled, [bool]$skipVehicleNames, [string]$language = 'auto') {
    if (@('auto', 'en', 'zh') -notcontains $language) { $language = 'auto' }
    $f = Join-Path $target 'real-florida-prefs.json'
    $clean = @($disabled | Where-Object { $_ } | Select-Object -Unique)
    if ($clean.Count -or $skipVehicleNames -or $language -ne 'auto') {
        $obj = [ordered]@{ disabled_parts = $clean; skip_vehicle_names = $skipVehicleNames }
        if ($language -ne 'auto') { $obj['language'] = $language }
        [System.IO.File]::WriteAllText($f, ($obj | ConvertTo-Json))
    } elseif (Test-Path -LiteralPath $f) {
        Remove-Item -LiteralPath $f -Force
    }
}

# '' = not there, 'old' = there without a version number, otherwise the version
function Get-Version($setup, [string]$target) {
    $h = Get-Installed $target; $there = $false
    foreach ($p in @($setup.parts | Where-Object { -not $_.elsewhere })) { foreach ($d in @($p.folders)) { if ($d -and (Test-Path -LiteralPath (Join-Path $target $d))) { $there = $true } } }
    if (-not $there) {
        foreach ($p in @($setup.parts | Where-Object { -not $_.elsewhere })) {
            foreach ($f in @($p.files)) {
                if (-not $f) { continue }
                $i = $f.LastIndexOf('/'); $pd = Join-Path $target $f.Substring(0, $i)
                if ([System.IO.Directory]::Exists($pd) -and [System.IO.Directory]::GetFiles($pd, $f.Substring($i + 1)).Length) { $there = $true }
            }
        }
    }
    if (-not $there) { return '' }
    if ($h[$setup.id]) { return $h[$setup.id] }; return 'old'
}

function New-SetupState([string]$root, $setup, [string]$target, $gameDir, [bool]$radio, [bool]$remove, [string[]]$disabledParts = @(), [bool]$skipVehicleNames = $false, [string]$lang = 'en', [string]$cfgLang = 'auto') {
    if (@('auto', 'en', 'zh') -notcontains $cfgLang) { $cfgLang = 'auto' }
    $lang = Get-UiLanguage $lang
    return [hashtable]::Synchronized(@{
        Root = $root; Setup = $setup; Target = $target; GameDir = $gameDir; Radio = $radio; Remove = $remove
        DisabledParts = @($disabledParts | Where-Object { $_ } | Select-Object -Unique)
        SkipVehicleNames = $skipVehicleNames; Lang = $lang; CfgLang = $cfgLang
        Step = 'Getting ready'; Copied = [long]0; ToCopy = [long]0; Read = [long]0; ToRead = [long]0; Progress = $null; Finished = $false; Cancel = $false; Error = $null; Notes = (New-Object System.Collections.ArrayList); Log = (New-Object System.Collections.ArrayList)
    })
}

# Runs the installation next to the window, so the window never freezes
function Start-Setup($S) {
    $rs = [runspacefactory]::CreateRunspace(); $rs.ApartmentState = 'MTA'; $rs.Open()
    $ps = [powershell]::Create(); $ps.Runspace = $rs
    [void]$ps.AddScript([System.IO.File]::ReadAllText((Join-Path $S.Root 'installer\engine.ps1')))
    [void]$ps.AddStatement().AddCommand('Invoke-Setup').AddArgument($S)
    return @{ Shell = $ps; Handle = $ps.BeginInvoke(); Runspace = $rs }
}

# 0 to 1. Copying is about two thirds of the time, the pictures are the rest.
function Get-SetupProgress($S) {
    if ($S.Finished -and -not $S.Error) { return 1.0 }
    $c = [long]0; if ($S.Progress) { foreach ($v in $S.Progress) { $c += $v } }; $S.Copied = $c
    $r = [long]0; if ($S.ReadBy) { foreach ($v in $S.ReadBy) { $r += $v } }; $S.Read = $r
    $a = if ($S.ToCopy) { [Math]::Min(1.0, [double]$c / $S.ToCopy) } else { 1.0 }; $b = if ($S.ToRead) { [Math]::Min(1.0, [double]$r / $S.ToRead) } else { 0.0 }
    return [Math]::Min(0.995, 0.65 * $a + 0.35 * $b)
}

function Write-SetupLog($S, [string]$text) { [void]$S.Log.Add(('{0:HH:mm:ss}  {1}' -f (Get-Date), $text)) }

# Only ever deletes below the mods and scripts folders of the launcher
function Get-OwnPath([string]$target, [string]$rel) {
    $p = [System.IO.Path]::GetFullPath((Join-Path $target $rel))
    if (-not ($p.StartsWith($target + '\mods\', 'OrdinalIgnoreCase') -or $p.StartsWith($target + '\scripts\', 'OrdinalIgnoreCase')) -or $rel -match '\.\.' -or ($rel.TrimEnd('\', '/') -split '[\\/]').Count -lt 2) { throw "This path does not belong to the mod: $rel" }
    return $p
}
function Remove-OwnFile([string]$path) {
    if ([System.IO.File]::Exists($path)) { [System.IO.File]::SetAttributes($path, 'Normal'); [System.IO.File]::Delete($path) }
}
function Remove-OwnFolder([string]$path) {
    if (-not [System.IO.Directory]::Exists($path)) { return }
    if (-not ([System.IO.File]::GetAttributes($path) -band [System.IO.FileAttributes]::ReparsePoint)) {
        foreach ($f in (New-Object System.IO.DirectoryInfo $path).GetFiles('*', 'AllDirectories')) { if ($f.IsReadOnly) { $f.IsReadOnly = $false } }
    }
    [System.IO.Directory]::Delete($path, $true)
}

# Gives VISE 4,096 places for names and a 2,048 KiB store (VISE v1.0.0+; older VISE clamps to 1,024 cleanly). Every other line of vise.ini stays untouched.
function Set-ViseNames([string]$target) {
    $ini = Join-Path $target 'vise.ini'; $enc = [System.Text.Encoding]::GetEncoding(28591)
    $text = if ([System.IO.File]::Exists($ini)) { [System.IO.File]::ReadAllText($ini, $enc) } else { '' }
    $nl = if ($text -match "`r`n" -or -not $text) { "`r`n" } else { "`n" }
    $lines = New-Object 'System.Collections.Generic.List[string]'; foreach ($l in ($text -split "`r?`n")) { $lines.Add($l) }
    $bom = $enc.GetString([byte[]](0xEF, 0xBB, 0xBF)); $start = -1; $end = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $t = $lines[$i].Replace($bom, '').Trim()
        if ($t -match '^\[(.+)\]$') { if ($start -ge 0) { $end = $i; break }; if ($Matches[1].Trim() -eq 'vise') { $start = $i } }
    }
    if ($start -lt 0) { $lines.Insert(0, '[vise]'); $start = 0; $end = 1; if ($lines.Count -gt 1 -and $lines[1].StartsWith($bom)) { $lines[1] = $lines[1].Substring(3) } }
    if ($end -lt 0) { $end = $lines.Count }
    while ($end -gt $start + 1 -and -not $lines[$end - 1].Trim()) { $end-- }
    $changed = $false
    $want = [ordered]@{ text_label_max_overrides = 4096; text_label_store_kib = 2048 }
    foreach ($key in $want.Keys) {
        $val = $want[$key]; $found = $false
        for ($i = $start + 1; $i -lt $end; $i++) {
            if ($lines[$i].Trim() -match "^$key\s*=\s*(\d+)") { $found = $true; if ([long]$Matches[1] -lt $val) { $lines[$i] = "$key = $val"; $changed = $true } }
        }
        if (-not $found) { $lines.Insert($end, "$key = $val"); $end++; $changed = $true }
    }
    if ($changed) { [System.IO.File]::WriteAllText($ini, ($lines -join $nl), $enc) }
    return $changed
}

# Manages auto-generated user_real_brands_vi.luau when user toggles "Skip vehicle names", while NEVER overwriting hand-edited user overrides!
function Set-VehicleNameOverride([string]$target, [bool]$skipVehicleNames, [string]$language = 'auto') {
    if (@('auto', 'en', 'zh') -notcontains $language) { $language = 'auto' }
    $marker = '-- Auto-generated by Real Florida Installer (delete or edit freely)'
    $p = Get-OwnPath $target 'scripts/lib/user_real_brands_vi.luau'
    $exists = [System.IO.File]::Exists($p)
    $isAuto = $false
    if ($exists) {
        try { $first = ([System.IO.File]::ReadAllText($p) -split "`r?`n")[0]; $isAuto = ($first.Trim() -eq $marker) } catch {}
    }
    if ($skipVehicleNames -or $language -ne 'auto') {
        if ($exists -and -not $isAuto) { return 'custom' }
        [void][System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($p))
        $lines = @($marker)
        if ($skipVehicleNames) {
            $lines += @(
                '-- Vehicle makes/models disabled so another vehicle pack can manage car names; guns & clothes stay enabled.'
                'return {'
                '    enabled = {'
                '        car_makes = false,'
                '        car_models_iconic = false,'
                '        car_models_expanded = false,'
                '        vehicle_names = false,'
                '        vehicle_info_names = false,'
                '    },'
            )
        } else {
            $lines += "-- Car name language (Config.language) selected in the installer."
            $lines += 'return {'
        }
        if ($language -ne 'auto') { $lines += "    language = `"$language`"," }
        $lines += '}'
        [System.IO.File]::WriteAllText($p, (($lines -join "`n") + "`n"))
        if ($skipVehicleNames) { return 'written' }
        return 'written_language'
    } elseif ($exists -and $isAuto) {
        Remove-OwnFile $p
        return 'removed'
    }
    return 'none'
}

# Several small workers share one list
function Invoke-Workers($S, [int]$count, [string]$code, [object[]]$shared) {
    $pool = [runspacefactory]::CreateRunspacePool(1, $count); $pool.Open(); $jobs = @()
    try {
        foreach ($w in 0..($count - 1)) {
            $ps = [powershell]::Create(); $ps.RunspacePool = $pool; [void]$ps.AddScript($code).AddArgument($S).AddArgument($w)
            foreach ($x in $shared) { [void]$ps.AddArgument($x) }
            $jobs += @{ Shell = $ps; Handle = $ps.BeginInvoke() }
        }
        foreach ($j in $jobs) { [void]$j.Shell.EndInvoke($j.Handle); $j.Shell.Dispose() }
    } finally { $pool.Close() }
    if ($S.WorkError) { throw $S.WorkError }
    if ($S.Cancel) { throw (New-Object System.OperationCanceledException 'Stopped.') }
}

function Get-PlainError($e, [string]$target) {
    $x = $e.Exception; while ($x.InnerException) { $x = $x.InnerException }
    $code = $x.HResult -band 0xFFFF
    if ($x -is [System.OperationCanceledException]) { return 'Stopped before the end. The mod is only half installed until you run the installer again.' }
    if ($x -is [System.IO.PathTooLongException]) { return 'The folder of the installer has a very long path. Extract the zip into a short one, such as C:\RealFlorida, and start Install.bat there.' }
    if ($x -is [System.UnauthorizedAccessException]) { return "Windows does not allow writing here: $($x.Message) Close the game and its launcher, then try again. If it still fails, right-click Install.bat and choose 'Run as administrator'." }
    if ($code -eq 112 -or $code -eq 39) { return 'The drive is full. Free some space, then press Install again.' }
    if ($code -eq 32 -or $code -eq 33) { return "A file is still in use: $($x.Message) Close the game and its launcher, then press Install again." }
    return $x.Message
}

# Folders of the mod with everything in them, single files by name, and shared folders only when they are empty
function Remove-Part([string]$target, $part) {
    foreach ($d in @($part.folders)) { if ($d) { Remove-OwnFolder (Get-OwnPath $target $d) } }
    foreach ($f in @($part.files)) {
        if (-not $f) { continue }
        $i = $f.LastIndexOf('/'); $pd = Join-Path $target $f.Substring(0, $i)
        if ([System.IO.Directory]::Exists($pd)) { foreach ($x in [System.IO.Directory]::GetFiles($pd, $f.Substring($i + 1))) { Remove-OwnFile (Get-OwnPath $target $x.Substring($target.Length + 1)) } }
    }
    foreach ($d in @($part.empty)) { if ($d) { $p = Get-OwnPath $target $d; if ([System.IO.Directory]::Exists($p) -and -not [System.IO.Directory]::GetFileSystemEntries($p).Length) { [System.IO.Directory]::Delete($p) } } }
}
function Remove-Old([string]$target, $setup) {
    foreach ($rel in @($setup.old)) { if ($rel) { $p = Get-OwnPath $target $rel; Remove-OwnFile $p; Remove-OwnFolder $p } }
}

function Invoke-Setup($S) {
    $ErrorActionPreference = 'Stop'; $target = $S.Target; $setup = $S.Setup
    try {
        Write-SetupLog $S "$(if ($S.Remove) { 'Removing' } else { 'Installing' }) $($setup.title) $($setup.version), folder $target"
        if (Test-GameRunning) { throw 'GTA VI is running. Close the game first, then try again.' }
        if ($S.Remove) { Invoke-Remove $S } else { Invoke-Install $S }
        $S.Step = 'Done'; Write-SetupLog $S 'Done'
    } catch {
        $S.Error = Get-PlainError $_ $target; Write-SetupLog $S "STOPPED: $($S.Error)"; Write-SetupLog $S "$($_.Exception.GetType().Name) at line $($_.InvocationInfo.ScriptLineNumber)"
    }
    try { [System.IO.File]::WriteAllLines((Join-Path $S.Root 'install-log.txt'), [string[]]@($S.Log)) } catch {}
    $S.Finished = $true
}

function Invoke-Remove($S) {
    $target = $S.Target; $setup = $S.Setup; $S.Step = 'Removing'
    $S.ToCopy = @($setup.parts).Count; $S.Progress = New-Object 'long[]' 1
    foreach ($part in @($setup.parts)) { Remove-Part $target $part; $S.Progress[0]++ }
    Remove-Old $target $setup
    foreach ($root in @($setup.roots)) { if ($root) { Remove-OwnFolder (Get-OwnPath $target $root) } }
    if ($setup.radio) { Remove-Radio $S }
    [void](Set-VehicleNameOverride $target $false)
    Set-Prefs $target @() $false
    Set-Installed $target $setup ''
}

function Invoke-Install($S) {
        $target = $S.Target; $setup = $S.Setup; $bin = Join-Path $S.Root 'bin'
        $disabledSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        foreach ($id in @($S.DisabledParts)) { if ($id) { [void]$disabledSet.Add([string]$id) } }
        $activeParts = @($setup.parts | Where-Object { -not $disabledSet.Contains([string]$_.id) })
        $skippedParts = @($setup.parts | Where-Object { $disabledSet.Contains([string]$_.id) })
        if ($activeParts.Count -eq 0) { throw 'At least one part must stay selected. To remove everything, press Uninstall instead.' }
        if ($skippedParts.Count) { Write-SetupLog $S ("Skipping unchecked parts: " + (($skippedParts | ForEach-Object { $_.id }) -join ', ')) }

        # 1. What has to be copied, and is the download complete? Nothing is changed before this is clear.
        $S.Step = 'Checking the download'
        if ($setup.after -and -not (Test-Path -LiteralPath (Join-Path $target $setup.after.folder))) { throw $setup.after.text }
        $first = New-Object 'System.Collections.Generic.List[object]'; $last = New-Object 'System.Collections.Generic.List[object]'
        $wanted = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase); $dirs = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        $need = [long]0; $copy = [long]0
        foreach ($part in $activeParts) {
            if ($part.elsewhere) { continue }
            $list = New-Object 'System.Collections.Generic.List[System.IO.FileInfo]'
            foreach ($d in @($part.folders)) { if ($d) { $sd = New-Object System.IO.DirectoryInfo (Join-Path $bin $d); if ($sd.Exists) { $list.AddRange([System.IO.FileInfo[]]$sd.GetFiles('*', 'AllDirectories')) } } }
            foreach ($f in @($part.files)) { if ($f) { $sd = New-Object System.IO.DirectoryInfo (Join-Path $bin (Split-Path -Parent $f)); if ($sd.Exists) { $list.AddRange([System.IO.FileInfo[]]$sd.GetFiles((Split-Path -Leaf $f))) } } }
            $bytes = [long]0
            foreach ($f in $list) {
                $dst = Join-Path $target $f.FullName.Substring($bin.Length + 1); [void]$wanted.Add($dst); [void]$dirs.Add([System.IO.Path]::GetDirectoryName($dst)); $bytes += $f.Length
                $old = New-Object System.IO.FileInfo $dst; $need += $f.Length; if ($old.Exists) { $need -= $old.Length }
                $item = [object[]]@($f.FullName, $dst, $f.Length, $f.LastWriteTimeUtc)
                # The main scripts go last, after everything they load
                if ($dst -match '\\scripts\\[^\\]+\.luau$') { $last.Add($item) } else { $first.Add($item) }
            }
            if ($list.Count -ne $part.count -or $bytes -ne $part.bytes) { throw "The download is not complete: '$($part.name)' has $($list.Count) of $($part.count) files. Extract the whole zip again, or download it again." }
            $copy += $bytes
        }
        try { $free = (New-Object System.IO.DriveInfo ([System.IO.Path]::GetPathRoot($target))).AvailableFreeSpace } catch { $free = [long]::MaxValue }
        if ($need + 200MB -gt $free) { throw ('Not enough space on drive {0} This needs {1:N1} GB more.' -f [System.IO.Path]::GetPathRoot($target), (($need + 200MB - $free) / 1GB)) }
        $S.ToCopy = $copy
        if ($S.Cancel) { throw (New-Object System.OperationCanceledException 'Stopped.') }

        # 2. Take away what older versions left behind, plus any parts the user unchecked
        $S.Step = 'Removing old files'; Remove-Old $target $setup
        foreach ($part in $skippedParts) { if (-not $part.elsewhere) { Remove-Part $target $part } }
        foreach ($part in $activeParts) {
            if ($part.elsewhere) { continue }
            foreach ($d in @($part.folders)) {
                if (-not $d) { continue }
                $p = Get-OwnPath $target $d
                if ([System.IO.Directory]::Exists($p)) { foreach ($x in [System.IO.Directory]::GetFiles($p, '*', 'AllDirectories')) { if (-not $wanted.Contains($x)) { Remove-OwnFile $x } } }
            }
        }
        foreach ($root in @($setup.roots)) {
            if (-not $root) { continue }
            $p = Get-OwnPath $target $root; if (-not [System.IO.Directory]::Exists($p)) { continue }
            foreach ($x in [System.IO.Directory]::GetFiles($p)) { if (-not $wanted.Contains($x)) { Remove-OwnFile $x } }
            foreach ($x in [System.IO.Directory]::GetDirectories($p)) {
                $rel = ($root + '/' + (Split-Path -Leaf $x)); if (-not (@($activeParts | ForEach-Object { $_.folders }) -contains $rel)) { Remove-OwnFolder $x }
            }
        }

        # 3. Copy. A file that is already there unchanged is skipped, so a second run is quick.
        $S.Step = 'Copying'; $workers = 4
        foreach ($d in $dirs) { [void][System.IO.Directory]::CreateDirectory($d) }
        $S.Progress = New-Object 'long[]' $workers
        $code = { param($S, $w, $queue)
            $item = $null
            while (-not $S.Cancel -and -not $S.WorkError -and $queue.TryDequeue([ref]$item)) {
                try {
                    $dst = New-Object System.IO.FileInfo $item[1]
                    if (-not ($dst.Exists -and $dst.Length -eq $item[2] -and $dst.LastWriteTimeUtc -eq $item[3])) {
                        if ($dst.Exists -and $dst.IsReadOnly) { $dst.IsReadOnly = $false }
                        [System.IO.File]::Copy($item[0], $item[1], $true); $dst.Refresh()
                        if (-not $dst.Exists -or $dst.Length -ne $item[2]) { throw (New-Object System.IO.IOException "This file did not arrive complete: $($item[1])") }
                    }
                    $S.Progress[$w] += $item[2]
                } catch { $S.WorkError = $_.Exception }
            }
        }
        foreach ($batch in @($first, $last)) {
            $queue = New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]'; foreach ($i in $batch) { $queue.Enqueue($i) }
            Invoke-Workers $S $workers $code.ToString() @(, $queue)
        }
        foreach ($p in $wanted) { if (-not [System.IO.File]::Exists($p)) { throw "This file is missing after copying: $p. Your virus scanner may have blocked it." } }
        Write-SetupLog $S "Copied $($wanted.Count) files, $([Math]::Round($copy / 1MB)) MB"

        # 4. Settings
        $S.Step = 'Settings'
        if (@($activeParts | Where-Object { $_.names -and -not $_.elsewhere }).Count) { if (Set-ViseNames $target) { Write-SetupLog $S 'vise.ini: 4,096 places for names (2,048 KiB)' } }
        if (@($activeParts | Where-Object { $_.id -eq 'names' -and -not $_.elsewhere }).Count) {
            $cfg = if ($S.CfgLang) { [string]$S.CfgLang } else { 'auto' }
            $ovr = Set-VehicleNameOverride $target ([bool]$S.SkipVehicleNames) $cfg
            if ($ovr -eq 'written') { Write-SetupLog $S 'Wrote scripts/lib/user_real_brands_vi.luau (vehicle names skipped; guns & clothes kept)' }
            elseif ($ovr -eq 'written_language') { Write-SetupLog $S "Wrote scripts/lib/user_real_brands_vi.luau (Config.language = $cfg)" }
            elseif ($ovr -eq 'custom') {
                Write-SetupLog $S 'Kept your existing custom scripts/lib/user_real_brands_vi.luau untouched'
                if ($cfg -ne 'auto') { [void]$S.Notes.Add("Your custom scripts/lib/user_real_brands_vi.luau was kept, so the car name language was not set automatically. Set language = `"$cfg`" inside it, or delete it and install again.") }
            }
        }
        if ($S.GameDir) {
            $link = Join-Path $target 'data\ttdb'
            if (-not (Test-Path -LiteralPath $link)) {
                [void][System.IO.Directory]::CreateDirectory((Join-Path $target 'data')); [void](New-Item -ItemType Junction -Path $link -Value (Join-Path $S.GameDir 'data\ttdb')); Write-SetupLog $S 'Linked data\ttdb'
            }
        }
        if ($setup.radio) { Set-Radio $S }
        $prefLang = if ($S.CfgLang) { [string]$S.CfgLang } else { 'auto' }
        Set-Prefs $target @($S.DisabledParts) ([bool]$S.SkipVehicleNames) $prefLang
        Set-Installed $target $setup $setup.version

        # 5. Windows checks every new file the first time a program opens it. The game reads all pictures while it starts, and that
        # check made the first start so slow that no picture showed up. Opening them all once here gets it done before the game runs.
        $S.Step = 'Getting the pictures ready'
        $tex = Join-Path $target 'mods\textures'
        if ([System.IO.Directory]::Exists($tex)) {
            $queue = New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]'; $sum = [long]0
            foreach ($f in (New-Object System.IO.DirectoryInfo $tex).GetFiles('*.dgtex', 'AllDirectories')) { $queue.Enqueue($f); $sum += $f.Length }
            $S.ReadBy = New-Object 'long[]' $workers; $S.ToRead = $sum
            Invoke-Workers $S $workers ({ param($S, $w, $queue)
                $f = $null; while (-not $S.Cancel -and $queue.TryDequeue([ref]$f)) { try { [void][System.IO.File]::ReadAllBytes($f.FullName) } catch {}; $S.ReadBy[$w] += $f.Length }
            }).ToString() @(, $queue)
        }

        # 6. Things you should know
        $needs = @($activeParts | Where-Object { -not $_.elsewhere } | ForEach-Object { $_.needs } | Select-Object -Unique)
        foreach ($n in @(@('vise-vfs.asi', 'the new signs, buildings and car badges'), @('vise-textures.asi', 'the new pictures'), @('vise-luau.asi', 'the real names'))) {
            if ($needs -contains $n[0] -and -not (Test-Path -LiteralPath (Join-Path $target "plugins\$($n[0])"))) { [void]$S.Notes.Add("VISE is missing plugins\$($n[0]), so $($n[1]) will not show. Update VISE.") }
        }
        $texCap = 1024MB; $viseV = $null
        try {
            $v = [version](([System.IO.File]::ReadAllText((Join-Path $target 'vise-bundle.json')) | ConvertFrom-Json).version)
            $viseV = $v; if ($v -ge [version]'1.0.0') { $texCap = 2048MB }
            if ($v -lt [version]'1.2.1') { [void]$S.Notes.Add("Your VISE is $v. Versions before 1.2.1 can leave far buildings black and signs and car badges white. Update VISE.") }
        } catch {}
        if ($S.ToRead -gt $texCap) { [void]$S.Notes.Add(('All your mods together have {0:N0} MB of pictures, exceeding VISE''s {1:N0} MB texture pool limit. Update to VISE 1.0.0+ or uncheck parts in Customize.' -f ($S.ToRead / 1MB), ($texCap / 1MB))) }
        foreach ($m in @('RealPlaces_BySFXenzo.asi', 'RealBrands_BySFXenzo.asi')) { if (Test-Path -LiteralPath (Join-Path $target "mods\$m")) { [void]$S.Notes.Add("The old mod mods\$m is still there and can crash the game. Remove it.") } }
        # LARP 0.9 starts from its main folder and does not look into bin, where its launcher still puts VISE
        $up = Split-Path -Parent $target
        if ((Split-Path -Leaf $target) -eq 'bin' -and $up -and -not (Test-Path -LiteralPath (Join-Path $target 'larp.exe')) -and (Test-Path -LiteralPath (Join-Path $up 'larp.exe'))) {
            [void]$S.Notes.Add("This version of LARP starts from its main folder and does not look into bin, so the game cannot see VISE or this mod there. Install VISE into $up and then run Install.bat again.")
        }
        # The Native versions: VISE can replace models of the game there since 1.2.2
        if ((-not $viseV -or $viseV -lt [version]'1.2.2') -and ((Split-Path -Leaf $target) -eq 'native' -or (Test-Path -LiteralPath (Join-Path $target 'native\tequila.exe')) -or (Test-Path -LiteralPath (Join-Path $target 'native\darner.exe')))) {
            [void]$S.Notes.Add('Your launcher can also run the game as Native. New signs and car badges only load there with VISE 1.2.2 or newer. Update VISE, or start the Classic version.')
        }
        # The game keeps drive G: for itself: VISE cannot read models from there, only pictures
        if ($target -match '^[Gg]:') { [void]$S.Notes.Add('Your launcher is on drive G:. GTA VI keeps that drive letter for itself, so car badges, signs and shoes cannot load from there. Move the launcher folder to another drive, for example C: or D:.') }
        if ($null -eq $S.GameDir) { [void]$S.Notes.Add('The game folder was not found. If the pictures do not show, run this again and choose it.') }
        if ($skippedParts.Count -or $S.SkipVehicleNames) { [void]$S.Notes.Add('Your part choices were saved and will be remembered automatically on future updates.') }
        foreach ($n in $S.Notes) { Write-SetupLog $S "NOTE: $n" }
}

# Real Miami Radio is off unless asked for: on game build 1.0.2.1 it can crash the game while loading.
function Set-Radio($S) {
    $scripts = Join-Path $S.Target 'scripts'; $live = Join-Path $scripts 'real_miami_radio.luau'
    if ($S.Radio) {
        $src = Join-Path $S.Root 'optional\real-miami-radio\scripts'; $lib = Join-Path $scripts 'lib'; $dst = Join-Path $scripts 'real_miami_radio'
        [void][System.IO.Directory]::CreateDirectory($lib); [void][System.IO.Directory]::CreateDirectory((Join-Path $dst 'tiles'))
        Copy-Item -LiteralPath (Join-Path $src 'lib\real_miami_radio_config.luau') -Destination $lib -Force
        Copy-Item -Path (Join-Path $src 'real_miami_radio\tiles\*') -Destination (Join-Path $dst 'tiles') -Force
        foreach ($st in (Get-ChildItem -LiteralPath (Join-Path $src 'real_miami_radio\stations') -Directory)) {
            $d = Join-Path $dst ('stations\' + $st.Name); [void][System.IO.Directory]::CreateDirectory($d); Copy-Item -Path (Join-Path $st.FullName '*') -Destination $d -Force
        }
        Copy-Item -LiteralPath (Join-Path $src 'real_miami_radio.luau') -Destination $live -Force
        & (Join-Path $S.Root 'optional\real-miami-radio\Sync-Radio-Tracks.ps1') -RunnerDir $S.Target | Out-Null
        [void]$S.Notes.Add('Real Miami Radio is on. It is experimental: if the game crashes while loading, run Install.bat again to turn it off.')
    } elseif (Test-Path -LiteralPath $live) {
        $off = Join-Path $scripts '.disabled'; [void][System.IO.Directory]::CreateDirectory($off); Move-Item -LiteralPath $live -Destination (Join-Path $off 'real_miami_radio.luau') -Force
        [void]$S.Notes.Add('Real Miami Radio was turned off, because it can crash the game while loading. Your music files are untouched.')
    }
}

# The radio's own files go, songs you added stay
function Remove-Radio($S) {
    $scripts = Join-Path $S.Target 'scripts'
    foreach ($f in @('real_miami_radio.luau', 'lib\real_miami_radio_config.luau', 'lib\real_miami_radio_tracks.luau', '.disabled\real_miami_radio.luau')) { Remove-OwnFile (Join-Path $scripts $f) }
    $dir = Join-Path $scripts 'real_miami_radio'; $src = Join-Path $S.Root 'optional\real-miami-radio\scripts\real_miami_radio'
    if (-not (Test-Path -LiteralPath $dir) -or -not (Test-Path -LiteralPath $src)) { return }
    foreach ($f in @(Get-ChildItem -LiteralPath $src -Recurse -File)) { Remove-OwnFile (Join-Path $dir $f.FullName.Substring($src.Length + 1)) }
    foreach ($d in @(Get-ChildItem -LiteralPath $dir -Recurse -Directory | Sort-Object { $_.FullName.Length } -Descending | ForEach-Object { $_.FullName }) + @($dir)) { if (-not [System.IO.Directory]::GetFileSystemEntries($d).Length) { [System.IO.Directory]::Delete($d) } }
    if (Test-Path -LiteralPath $dir) { [void]$S.Notes.Add("Your own radio songs are still in $dir") }
}
