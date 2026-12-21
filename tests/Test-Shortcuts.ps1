[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'scripts\ProxyLauncher.Common.ps1')
. (Join-Path $PSScriptRoot 'TestSupport.ps1')

foreach ($name in 'NUL.lnk','COM1.lnk','CON.custom.lnk','.lnk',"bad`n.lnk",'C:fake.lnk','..\fake.lnk') {
    $rejected = $false
    try { $null = Get-DesktopShortcutPath -ShortcutName $name } catch { $rejected = $true }
    Assert $rejected 'unsafe shortcut filename'
}
foreach ($path in 'C:Antigravity.exe','\folder\Antigravity.exe') {
    $message = ''
    try { $null = Find-AntigravityPath -ExplicitPath $path } catch { $message = $_.Exception.Message }
    Assert ($message -match 'absolute path') 'drive-relative and current-drive paths are not absolute'
}

$temp = New-LauncherTestDirectory
try {
    $launcher = Join-Path $temp 'folder with spaces\Start-AntigravityWithCurrentProxy.ps1'
    $app = Join-Path $temp 'custom app\Antigravity.exe'
    $linkPath = Join-Path $temp 'offline.lnk'
    $target = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $wsh = New-Object -ComObject WScript.Shell
    $base = Get-AutoShortcutArguments $launcher
    $arguments = Get-AutoShortcutArguments -Launcher $launcher -AppPath $app
    Assert ($arguments -ceq ($base + ' -AppPath "' + $app + '"')) 'explicit app location survives shortcut creation'
    foreach ($commandLine in $base, $arguments) {
        $link = $wsh.CreateShortcut($linkPath)
        $link.TargetPath = $target
        $link.Arguments = $commandLine
        $link.Save()
        $readback = $wsh.CreateShortcut($linkPath)
        Assert (Test-AutoShortcutOwnership $readback $launcher) 'original and explicit-path .lnk files round-trip through Windows'
        Assert (-not (Test-AutoShortcutOwnership $readback (Join-Path $temp 'other\Start-AntigravityWithCurrentProxy.ps1'))) 'another checkout is not owned'
    }
    foreach ($unsafe in @('-Command Write-Output Start-AntigravityWithCurrentProxy.ps1',
        ($base + ' -Other'), ($arguments + ' -Other'), ($base + ' -AppPath "C:\else.exe"'))) {
        $candidate = [pscustomobject]@{ TargetPath = $target; Arguments = $unsafe }
        Assert (-not (Test-AutoShortcutOwnership $candidate $launcher)) 'unrelated commands or extra arguments must never authorize removal'
    }
    $wrongTarget = [pscustomobject]@{ TargetPath = $env:ComSpec; Arguments = $base }
    Assert (-not (Test-AutoShortcutOwnership $wrongTarget $launcher)) 'unexpected shortcut target'
} finally { Remove-LauncherTestDirectory $temp }

# Never inspect or replace the user's real shortcut, even in preview tests.
$name = 'launcher-preview-' + [guid]::NewGuid().ToString('N') + '.lnk'
$previewPath = Get-DesktopShortcutPath $name
Assert (-not (Test-Path -LiteralPath $previewPath)) 'preview path must not exist before test'
$null = & (Join-Path $root 'scripts\install-auto.ps1') -ShortcutName $name -WhatIf
$row = & (Join-Path $root 'scripts\Get-ShortcutMetadata.ps1') -ShortcutName $name -AsJson | ConvertFrom-Json
Assert (-not $row.exists -and -not $row.ownedByProject -and $row.shortcutPath -eq $previewPath) 'install preview cannot create a shortcut'
$uninstall = & (Join-Path $root 'scripts\uninstall-auto.ps1') -ShortcutName $name -WhatIf -AsJson | ConvertFrom-Json
Assert ($uninstall.action -eq 'none' -and $uninstall.shortcutPath -eq $previewPath) 'remove preview of a missing shortcut'
Write-Host 'Temporary shortcut round-trip and ownership checks passed.'
