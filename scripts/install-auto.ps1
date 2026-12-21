[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ShortcutName = 'Antigravity (Auto Proxy).lnk',
    [string]$ShortcutDirectory = '',
    [string]$AppPath = '',
    [switch]$ReplaceExisting
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
$launcher = Join-Path $PSScriptRoot 'Start-AntigravityWithCurrentProxy.ps1'
if (-not (Test-Path -LiteralPath $launcher -PathType Leaf)) { throw "Launcher not found: $launcher" }
$resolvedAppPath = $null
if ($AppPath) {
    $resolvedAppPath = Find-AntigravityPath -ExplicitPath $AppPath
} elseif (-not $WhatIfPreference) {
    $config = Read-LauncherConfig -Path (Join-Path $PSScriptRoot '..\launcher.local.json')
    $resolvedAppPath = Find-AntigravityPath -ExplicitPath $config.AppPath
}
# Only pin a CLI override. Otherwise the launcher must re-read its config.
$shortcutApp = if ($AppPath) { $resolvedAppPath } else { '' }
$shortcut = Get-DesktopShortcutPath -ShortcutName $ShortcutName -ShortcutDirectory $ShortcutDirectory
if ((Test-Path -LiteralPath $shortcut) -and -not $ReplaceExisting) {
    throw "Shortcut already exists: $shortcut (use -ReplaceExisting to back it up and replace it)."
}

if ($PSCmdlet.ShouldProcess($shortcut, 'Create dynamic-proxy Antigravity shortcut')) {
    $wsh = New-Object -ComObject WScript.Shell
    if (Test-Path -LiteralPath $shortcut) {
        $backupPath = Get-UniqueBackupPath -TargetPath $shortcut
        [IO.File]::Copy($shortcut, $backupPath, $false)
        Write-Host "[i] Existing shortcut backed up to: $backupPath"
    }
    $s = $wsh.CreateShortcut($shortcut)
    $s.TargetPath = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $s.Arguments = Get-AutoShortcutArguments -Launcher $launcher -AppPath $shortcutApp
    $s.WorkingDirectory = Split-Path -Path $launcher -Parent
    if ($resolvedAppPath) { $s.IconLocation = "$resolvedAppPath,0" }
    $s.Description = 'Antigravity with a verified per-process local proxy'
    $s.Save()
    Write-Host "[+] Created: $shortcut"
    Write-Host '[!] Fully quit Antigravity before using this shortcut; it will not force-close an existing instance.'
}
