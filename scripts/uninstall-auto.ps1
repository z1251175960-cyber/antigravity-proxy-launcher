[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ShortcutName = 'Antigravity (Auto Proxy).lnk',
    [string]$ShortcutDirectory = '',
    [switch]$Archive,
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
    archivePath = $null
    backups = @(Get-ShortcutBackupFiles $shortcut)
}
if (-not (Test-Path -LiteralPath $shortcut)) {
    if ($AsJson) { [pscustomobject]$result | ConvertTo-Json -Depth 4 } else { Write-Host "[=] Shortcut not found: $shortcut" }
    return
}

$info = Get-Item -LiteralPath $shortcut -Force -ErrorAction Stop
if ($info -isnot [IO.FileInfo] -or ($info.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    throw 'Only regular shortcut files may be removed or archived.'
}
$wsh = New-Object -ComObject WScript.Shell
$existing = $wsh.CreateShortcut($shortcut)
$launcher = Join-Path $PSScriptRoot 'Start-AntigravityWithCurrentProxy.ps1'
if (-not (Test-AutoShortcutOwnership -Shortcut $existing -Launcher $launcher)) {
    throw 'Refusing to remove a shortcut not created by this project.'
}
$result.ownedByProject = $true

$operation = if ($Archive) { 'Archive dynamic-proxy Antigravity shortcut' } else { 'Remove dynamic-proxy Antigravity shortcut' }
if ($AsJson -and $WhatIfPreference) {
    if ($Archive) {
        $result.action = 'would_archive'
        $result.archivePath = Get-UniqueBackupPath $shortcut
    } else { $result.action = 'would_remove' }
} elseif ($PSCmdlet.ShouldProcess($shortcut, $operation)) {
    if (-not (Test-AutoShortcutOwnership ($wsh.CreateShortcut($shortcut)) $launcher)) {
        throw 'Shortcut changed during removal.'
    }
    if ($Archive) {
        $result.archivePath = Get-UniqueBackupPath $shortcut
        [IO.File]::Move($shortcut,$result.archivePath)
        $result.action = 'archived'
    } else {
        Remove-Item -LiteralPath $shortcut -Force
        $result.action = 'removed'
    }
    $backups = @(Get-ShortcutBackupFiles $shortcut)
    $result.backups = $backups
    if (-not $AsJson) {
        if ($Archive) { Write-Host "[+] Archived: $($result.archivePath)" }
        else { Write-Host "[+] Removed: $shortcut" }
        if ($backups) { Write-Host ("[i] Backups retained: " + ($backups -join ', ')) }
    }
} else {
    $result.action = 'skipped'
}
if ($AsJson) { [pscustomobject]$result | ConvertTo-Json -Depth 4 }
