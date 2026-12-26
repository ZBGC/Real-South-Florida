# window.ps1 - the installer window: Install, Update, Uninstall, plus optional part toggles remembered across updates.
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms

$Xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Width="760" SizeToContent="Height" ResizeMode="CanMinimize" WindowStartupLocation="CenterScreen" WindowStyle="SingleBorderWindow"
        FontFamily="Segoe UI" FontSize="14" Foreground="#F2F2F3" Background="#0B0B0C" UseLayoutRounding="True" TextOptions.TextFormattingMode="Display">
  <WindowChrome.WindowChrome><WindowChrome CaptionHeight="40" GlassFrameThickness="0,0,0,1" ResizeBorderThickness="0" CornerRadius="8" UseAeroCaptionButtons="False"/></WindowChrome.WindowChrome>
  <Window.TaskbarItemInfo><TaskbarItemInfo x:Name="Task"/></Window.TaskbarItemInfo>
  <Window.Resources>
    <Style x:Key="Focus"><Setter Property="Control.Template"><Setter.Value><ControlTemplate><Rectangle RadiusX="8" RadiusY="8" Stroke="#F2F2F3" StrokeThickness="1.5" Margin="-3"/></ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="Chrome" TargetType="Button">
      <Setter Property="Width" Value="46"/><Setter Property="Height" Value="32"/><Setter Property="Foreground" Value="White"/><Setter Property="FontFamily" Value="Segoe MDL2 Assets"/><Setter Property="FontSize" Value="10"/><Setter Property="WindowChrome.IsHitTestVisibleInChrome" Value="True"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="IsTabStop" Value="False"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="B" Background="#8C0B0B0C"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
        <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="#FF2E2E32"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="Link" TargetType="Button">
      <Setter Property="Foreground" Value="#F2F2F3"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FontSize" Value="13"/><Setter Property="FocusVisualStyle" Value="{StaticResource Focus}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border Background="Transparent" Padding="8,2"><TextBlock Text="{TemplateBinding Content}" Foreground="{TemplateBinding Foreground}" TextDecorations="Underline"/></Border></ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="CheckBox">
      <Setter Property="Foreground" Value="#E6E6EA"/><Setter Property="FontSize" Value="13"/><Setter Property="Margin" Value="0,3,10,3"/><Setter Property="Cursor" Value="Hand"/><Setter Property="VerticalContentAlignment" Value="Center"/>
    </Style>
    <!-- Tag "Main" is the button you most likely want: white. The others are dark. -->
    <Style TargetType="Button">
      <Setter Property="Foreground" Value="#F2F2F3"/><Setter Property="FontSize" Value="15"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Height" Value="46"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{StaticResource Focus}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="B" Background="#1C1C1F" CornerRadius="6"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="#2E2E32"/></Trigger>
          <Trigger Property="Tag" Value="Main"><Setter TargetName="B" Property="Background" Value="#F2F2F3"/><Setter Property="Foreground" Value="#0B0B0C"/></Trigger>
          <MultiTrigger><MultiTrigger.Conditions><Condition Property="Tag" Value="Main"/><Condition Property="IsMouseOver" Value="True"/></MultiTrigger.Conditions><Setter TargetName="B" Property="Background" Value="#FFFFFF"/></MultiTrigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="B" Property="Background" Value="#141416"/><Setter Property="Foreground" Value="#66666C"/></Trigger>
        </ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
  </Window.Resources>
  <Grid>
    <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
    <Image x:Name="Banner" Stretch="UniformToFill" Height="260" Width="760"/>
    <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Top">
      <Button x:Name="Min" Style="{StaticResource Chrome}" Content="&#xE921;" AutomationProperties.Name="Minimize"/><Button x:Name="Close" Style="{StaticResource Chrome}" Content="&#xE8BB;" AutomationProperties.Name="Close window"/>
    </StackPanel>
    <Grid Grid.Row="1" Margin="32,14,32,0" MinHeight="58">
      <StackPanel x:Name="Ready"><TextBlock x:Name="Line" FontSize="16" TextWrapping="Wrap"/>
        <TextBlock x:Name="More" Foreground="#A6A6AD" FontSize="13" TextWrapping="Wrap" Margin="0,4,0,0"/>
        <StackPanel x:Name="Where" Orientation="Horizontal" Margin="0,4,0,0">
          <TextBlock x:Name="Folder" Foreground="#A6A6AD" FontSize="13" TextTrimming="CharacterEllipsis" MaxWidth="430" VerticalAlignment="Center"/>
          <Button x:Name="Change" Style="{StaticResource Link}" Content="Change"/>
          <Button x:Name="ToggleParts" Style="{StaticResource Link}" Content="Customize parts" Visibility="Collapsed" Margin="6,0,0,0"/>
        </StackPanel></StackPanel>
      <StackPanel x:Name="Busy" Visibility="Collapsed"><DockPanel><TextBlock x:Name="Percent" DockPanel.Dock="Right" FontSize="16"/><TextBlock x:Name="Step" FontSize="16"/></DockPanel>
        <Border x:Name="Track" Height="6" CornerRadius="3" Background="#2A2A2E" Margin="0,14,0,0"><Border x:Name="Fill" CornerRadius="3" HorizontalAlignment="Left" Width="0" Background="#F2F2F3"/></Border></StackPanel>
    </Grid>
    <Border x:Name="PartsPanel" Grid.Row="2" Visibility="Collapsed" Margin="32,10,32,0" Padding="14,10" Background="#141418" BorderBrush="#2A2A2E" BorderThickness="1" CornerRadius="6">
      <StackPanel>
        <TextBlock Text="Uncheck anything you want to leave out (remembered on future updates):" Foreground="#A6A6AD" FontSize="12" Margin="0,0,0,6"/>
        <UniformGrid x:Name="PartsGrid" Columns="2"/>
        <Border x:Name="VehOptWrap" Visibility="Collapsed" BorderBrush="#2A2A2E" BorderThickness="0,1,0,0" Margin="0,8,0,0" Padding="0,8,0,0">
          <CheckBox x:Name="SkipVehNames" Content="Skip vehicle make/model names (keep gun &amp; clothing names — for use with another car pack)"/>
        </Border>
      </StackPanel>
    </Border>
    <UniformGrid Grid.Row="3" Columns="3" Margin="26,18,26,28"><Button x:Name="Install" Content="Install" Margin="6,0"/><Button x:Name="Update" Content="Update" Margin="6,0"/><Button x:Name="Remove" Content="Uninstall" Margin="6,0"/></UniformGrid>
  </Grid>
</Window>
'@

function New-SetupWindow([string]$root, $setup) {
    $w = [System.Windows.Markup.XamlReader]::Parse($Xaml); $u = @{ Window = $w; PartBoxes = @{} }
    foreach ($n in 'Task', 'Banner', 'Min', 'Close', 'Ready', 'Line', 'More', 'Where', 'Folder', 'Change', 'ToggleParts', 'PartsPanel', 'PartsGrid', 'VehOptWrap', 'SkipVehNames', 'Busy', 'Percent', 'Step', 'Track', 'Fill', 'Install', 'Update', 'Remove') { $u[$n] = $w.FindName($n) }
    $w.Title = "$($setup.title) $($setup.version)"
    foreach ($x in @(@('installer\banner.jpg', $true), @('installer\icon.png', $false))) {
        $f = Join-Path $root $x[0]; if (-not (Test-Path -LiteralPath $f)) { continue }
        $b = New-Object System.Windows.Media.Imaging.BitmapImage; $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.UriSource = New-Object System.Uri $f; $b.EndInit()
        if ($x[1]) { $u.Banner.Source = $b } else { $w.Icon = $b }
    }
    $localParts = @($setup.parts | Where-Object { -not $_.elsewhere })
    $hasNames = (@($localParts | Where-Object { $_.id -eq 'names' }).Count -gt 0)
    if ($localParts.Count -gt 1 -or $hasNames) {
        $u.ToggleParts.Visibility = 'Visible'
        foreach ($p in $localParts) {
            $cb = New-Object System.Windows.Controls.CheckBox
            $mb = [Math]::Round([double]$p.bytes / 1MB)
            $cb.Content = if ($mb -ge 1) { "$($p.name) ($mb MB)" } else { "$($p.name)" }
            $cb.IsChecked = $true
            $cb.Tag = [string]$p.id
            [void]$u.PartsGrid.Children.Add($cb)
            $u.PartBoxes[[string]$p.id] = $cb
        }
        if ($hasNames) { $u.VehOptWrap.Visibility = 'Visible' }
    }
    [System.Windows.Automation.AutomationProperties]::SetName($u.Banner, $setup.title)
    return $u
}

function Sync-PartsUI($u, $target) {
    $prefs = Get-Prefs $target
    foreach ($id in @($u.PartBoxes.Keys)) { $u.PartBoxes[$id].IsChecked = ($prefs.disabled_parts -notcontains $id) }
    $u.SkipVehNames.IsChecked = [bool]$prefs.skip_vehicle_names
    Update-PartsLink $u
}

function Get-DisabledPartsFromUI($u) {
    $off = @()
    foreach ($id in @($u.PartBoxes.Keys)) { if (-not $u.PartBoxes[$id].IsChecked) { $off += $id } }
    return $off
}

function Update-PartsLink($u) {
    if ($u.ToggleParts.Visibility -ne 'Visible') { return }
    $off = (Get-DisabledPartsFromUI $u).Count
    $extra = if ($u.SkipVehNames.IsChecked) { 1 } else { 0 }
    $arrow = if ($u.PartsPanel.Visibility -eq 'Visible') { '▾' } else { '▸' }
    $u.ToggleParts.Content = if ($off + $extra -gt 0) { "Customize parts ($($off + $extra) custom) $arrow" } else { "Customize parts $arrow" }
}

function Set-Text($block, [string]$text) { $block.Text = $text; $block.Visibility = if ($text) { 'Visible' } else { 'Collapsed' } }

# What is installed decides which buttons can be pressed. $said is the outcome of what was done last.
function Update-Ready($u, $setup, $st, [string]$said, [string]$more) {
    foreach ($n in 'Install', 'Update', 'Remove') { $u[$n].IsEnabled = $false; $u[$n].Tag = $null }
    $u.Busy.Visibility = 'Collapsed'; $u.Ready.Visibility = 'Visible'
    if (-not $st.Target) {
        Set-Text $u.Line 'VISE was not found on this PC.'; Set-Text $u.More 'Choose the folder of your launcher (VODKA, Tequila, LarpMoreBetter or larp) that has vise_core.dll. If there is no vise_core.dll, install VISE 1.0.0 or newer first.'
        $u.Folder.Visibility = 'Collapsed'; $u.Change.Content = 'Choose the folder'; $u.Change.Margin = '-8,0,0,0'; $u.PartsPanel.Visibility = 'Collapsed'; return
    }
    $u.Folder.Visibility = 'Visible'; $u.Folder.Text = $st.Target; $u.Folder.ToolTip = $st.Target; $u.Change.Content = 'Change'; $u.Change.Margin = '0'
    $v = if ($st.ContainsKey('Version')) { $st.Version } else { Get-Version $setup $st.Target }
    $new = $false; try { $new = [version]$v -gt [version]$setup.version } catch {}
    $line = if (-not $v) { 'Not installed yet.' } elseif ($v -eq 'old') { 'Already installed. This is version ' + $setup.version + '.' } elseif ($v -eq $setup.version) { "Version $v is installed." } elseif ($new) { "Version $v is installed, which is newer than this one." } else { "Version $v is installed. This is version $($setup.version)." }
    Set-Text $u.Line $(if ($said) { $said } else { $line }); Set-Text $u.More $more
    if ($st.Running) { Set-Text $u.More 'GTA VI is running. Close the game first.'; return }
    if ($v) { $u.Update.IsEnabled = $true; $u.Remove.IsEnabled = $true; if ($v -ne $setup.version -and -not $new) { $u.Update.Tag = 'Main' } } else { $u.Install.IsEnabled = $true; $u.Install.Tag = 'Main' }
}

function Update-Progress($u, $S) {
    $v = Get-SetupProgress $S
    $u.Percent.Text = '{0:N0} %' -f [Math]::Floor(100 * $v); $u.Step.Text = $S.Step; $u.Fill.Width = [Math]::Max(0.0, $u.Track.ActualWidth * $v); $u.Task.ProgressState = 'Normal'; $u.Task.ProgressValue = $v
}

function Set-Busy($u) {
    foreach ($n in 'Install', 'Update', 'Remove') { $u[$n].IsEnabled = $false; $u[$n].Tag = $null }
    $u.PartsPanel.Visibility = 'Collapsed'; Update-PartsLink $u
    $u.Fill.Width = 0; $u.Percent.Text = '0 %'; $u.Step.Text = 'Getting ready'; $u.Ready.Visibility = 'Collapsed'; $u.Busy.Visibility = 'Visible'
}

function Select-Folder([string]$text) {
    $d = New-Object System.Windows.Forms.FolderBrowserDialog; $d.Description = $text; $d.ShowNewFolderButton = $false
    if ($d.ShowDialog() -eq 'OK') { return $d.SelectedPath }; return $null
}

function Start-Work($u, $st, [bool]$remove) {
    $game = ''
    if (-not $remove) {
        $game = Find-GameDir $st.Target
        if ($null -eq $game) { $p = Select-Folder 'Choose your GTA VI game folder (the one with the folder data inside)'; if ($p -and (Test-Path -LiteralPath (Join-Path $p 'data\ttdb'))) { $game = $p } }
    }
    $off = Get-DisabledPartsFromUI $u
    $skipVeh = [bool]$u.SkipVehNames.IsChecked
    $st.S = New-SetupState $st.Root $st.Setup $st.Target $game $false $remove $off $skipVeh
    $st.Phase = 'busy'; Set-Busy $u; $st.Run = Start-Setup $st.S
}

function Show-SetupWindow([string]$root, $setup) {
    $script:st = @{ Root = $root; Setup = $setup; Target = (Find-ViseDir ''); Running = (Test-GameRunning); Phase = 'ready'; S = $null; Run = $null; Tick = 0 }
    $script:u = New-SetupWindow $root $setup
    if ($st.Target) { Sync-PartsUI $u $st.Target } else { Update-PartsLink $u }
    Update-Ready $u $setup $st '' ''
    $u.Min.Add_Click({ $u.Window.WindowState = 'Minimized' }); $u.Close.Add_Click({ $u.Window.Close() })
    $u.ToggleParts.Add_Click({
        $u.PartsPanel.Visibility = if ($u.PartsPanel.Visibility -eq 'Visible') { 'Collapsed' } else { 'Visible' }
        Update-PartsLink $u
    })
    foreach ($cb in $u.PartBoxes.Values) { $cb.Add_Click({ Update-PartsLink $u }) }
    $u.SkipVehNames.Add_Click({ Update-PartsLink $u })
    $u.Change.Add_Click({
        $p = Select-Folder 'Choose the folder of your launcher that has vise_core.dll (VODKA, Tequila, LarpMoreBetter, larp)'
        if ($p) {
            $f = Find-ViseDir $p
            if ($f) { $st.Target = $f; Sync-PartsUI $u $f; Update-Ready $u $st.Setup $st '' '' }
            else { Update-Ready $u $st.Setup $st 'That folder has no vise_core.dll.' 'Choose the folder of your launcher (VODKA, Tequila, LarpMoreBetter or larp) that has vise_core.dll. If VISE is not installed yet, install it first.' }
        }
    })
    $u.Install.Add_Click({ Start-Work $u $st $false }); $u.Update.Add_Click({ Start-Work $u $st $false })
    $u.Remove.Add_Click({ if ([System.Windows.MessageBox]::Show($u.Window, "Remove $($st.Setup.title) from the game?", $st.Setup.title, 'YesNo', 'Question', 'No') -eq 'Yes') { Start-Work $u $st $true } })
    $u.Window.Add_Closing({
        if ($st.Phase -ne 'busy') { return }
        $a = [System.Windows.MessageBox]::Show($u.Window, "This is not finished yet. If you stop now, the mod is only half installed until you run it again.`n`nStop anyway?", $st.Setup.title, 'YesNo', 'Warning', 'No')
        if ($a -ne 'Yes') { $_.Cancel = $true; return }
        $st.S.Cancel = $true; $end = (Get-Date).AddSeconds(8); while (-not $st.S.Finished -and (Get-Date) -lt $end) { Start-Sleep -Milliseconds 50 }
    })
    $t = New-Object System.Windows.Threading.DispatcherTimer; $t.Interval = [TimeSpan]::FromMilliseconds(100)
    $t.Add_Tick({
        if ($st.Phase -eq 'busy') {
            Update-Progress $u $st.S
            if ($st.S.Finished -or $st.Run.Handle.IsCompleted) {
                if (-not $st.S.Finished) { $st.S.Error = 'It stopped without a reason. Look into install-log.txt, then try again.' }
                $st.Phase = 'ready'; $st.Running = Test-GameRunning; $u.Task.ProgressState = if ($st.S.Error) { 'Error' } else { 'None' }
                $said = if ($st.S.Error) { if ($st.S.Remove) { 'It could not be removed completely.' } else { 'It could not be installed.' } } elseif ($st.S.Remove) { "$($st.Setup.title) is removed." } else { $st.Setup.done }
                Sync-PartsUI $u $st.Target
                Update-Ready $u $st.Setup $st $said ((@($st.S.Error) + @($st.S.Notes) | Where-Object { $_ }) -join "`n")
            }
        } else { $st.Tick++; if ($st.Tick % 15 -eq 0) { $r = Test-GameRunning; if ($r -ne $st.Running) { $st.Running = $r; Update-Ready $u $st.Setup $st '' '' } } }
    })
    # Started from a minimized console, so the window has to be brought up itself
    $u.Window.Add_ContentRendered({ $u.Window.WindowState = 'Normal'; [void]$u.Window.Activate(); foreach ($n in 'Install', 'Update') { if ($u[$n].Tag) { [void]$u[$n].Focus() } } })
    $t.Start(); [void]$u.Window.ShowDialog(); $t.Stop()
}
