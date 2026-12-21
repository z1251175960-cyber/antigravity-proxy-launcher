[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ShortcutName = 'Antigravity (Auto Proxy).lnk',
    [string]$ShortcutDirectory = '',
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')

$shortcut = Get-DesktopShortcutPath -ShortcutName $ShortcutName -ShortcutDirectory $ShortcutDirectory
$result = [ordered]@{
    shortcutPath = $shortcut
    exists = [bool](Test-Path -LiteralPath $shortcut -PathType Leaf)
    ownedByProject = $false
    action = 'none'
    backups = @()
}
if (-not (Test-Path -LiteralPath $shortcut)) {
    if ($AsJson) { [pscustomobject]$result | ConvertTo-Json -Depth 4 } else { Write-Host "[=] Shortcut not found: $shortcut" }
    return
}

$wsh = New-Object -ComObject WScript.Shell
$existing = $wsh.CreateShortcut($shortcut)
$launcher = Join-Path $PSScriptRoot 'Start-AntigravityWithCurrentProxy.ps1'
if (-not (Test-AutoShortcutOwnership -Shortcut $existing -Launcher $launcher)) {
    throw "Refusing to remove a shortcut not created by this project: $shortcut"
}
$result.ownedByProject = $true

if ($AsJson -and $WhatIfPreference) {
    $result.action = 'would_remove'
} elseif ($PSCmdlet.ShouldProcess($shortcut, 'Remove dynamic-proxy Antigravity shortcut')) {
    Remove-Item -LiteralPath $shortcut -Force
    $result.action = 'removed'
    $backupDirectory = Split-Path -Path $shortcut -Parent
    $backupName = (Split-Path -Path $shortcut -Leaf) + '.bak*'
    $backups = @(Get-ChildItem -LiteralPath $backupDirectory -Filter $backupName -File -ErrorAction SilentlyContinue)
    $result.backups = @($backups | ForEach-Object FullName)
    if (-not $AsJson) {
        Write-Host "[+] Removed: $shortcut"
        if ($backups) { Write-Host ("[i] Backups retained: " + (($backups | ForEach-Object FullName) -join ', ')) }
    }
} else {
    $result.action = 'skipped'
}
if ($AsJson) { [pscustomobject]$result | ConvertTo-Json -Depth 4 }
