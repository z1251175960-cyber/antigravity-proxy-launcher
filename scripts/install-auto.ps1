[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ShortcutName = 'Antigravity (Auto Proxy).lnk',
    [string]$AppPath = '',
    [switch]$ReplaceExisting
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
$launcher = Join-Path $PSScriptRoot 'Start-AntigravityWithCurrentProxy.ps1'
if (-not (Test-Path -LiteralPath $launcher -PathType Leaf)) { throw "Launcher not found: $launcher" }
$resolvedAppPath = if ($WhatIfPreference -and -not $AppPath) { $null } else { Find-AntigravityPath -ExplicitPath $AppPath }

$desktop = [Environment]::GetFolderPath('Desktop')
$shortcut = Get-DesktopShortcutPath -ShortcutName $ShortcutName
if ((Test-Path -LiteralPath $shortcut) -and -not $ReplaceExisting) {
    throw "Shortcut already exists: $shortcut (use -ReplaceExisting to back it up and replace it)."
}

if ($PSCmdlet.ShouldProcess($shortcut, 'Create dynamic-proxy Antigravity shortcut')) {
    $wsh = New-Object -ComObject WScript.Shell
    if (Test-Path -LiteralPath $shortcut) {
        $backupPath = Get-UniqueBackupPath -TargetPath $shortcut
        Copy-Item -LiteralPath $shortcut -Destination $backupPath
        Write-Host "[i] Existing shortcut backed up to: $backupPath"
    }
    $s = $wsh.CreateShortcut($shortcut)
    $s.TargetPath = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $s.Arguments = Join-WindowsCommandLineArguments -ArgumentList @('-NoLogo', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $launcher, '-Proxy', 'Auto')
    $s.WorkingDirectory = Split-Path -Path $launcher -Parent
    if ($resolvedAppPath) { $s.IconLocation = "$resolvedAppPath,0" }
    $s.Description = 'Antigravity with a verified per-process local proxy'
    $s.Save()
    Write-Host "[+] Created: $shortcut"
    Write-Host '[!] Fully quit Antigravity before using this shortcut; it will not force-close an existing instance.'
}
