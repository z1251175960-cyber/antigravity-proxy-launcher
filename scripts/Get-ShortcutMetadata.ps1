[CmdletBinding()]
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
    ownershipReason = 'missing'
    appPathPinned = $false
    configPathPinned = $false
    targetPath = $null
    argumentsPresent = $false
}
$result.backups = @(Get-ShortcutBackupFiles $shortcut)
$result.backupCount = $result.backups.Count
if ($result.exists) {
    $wsh = New-Object -ComObject WScript.Shell
    $item = $wsh.CreateShortcut($shortcut)
    $result.targetPath = $item.TargetPath
    $result.argumentsPresent = [bool]$item.Arguments
    $launcher = Join-Path $PSScriptRoot 'Start-AntigravityWithCurrentProxy.ps1'
    $owner = Get-AutoShortcutOwnership -Shortcut $item -Launcher $launcher
    $result.ownedByProject = $owner.owned
    $result.ownershipReason = $owner.reason
    $result.appPathPinned = $owner.appPathPinned
    $result.configPathPinned = $owner.configPathPinned
}
if ($AsJson) { $result | ConvertTo-Json -Depth 3 } else { [pscustomobject]$result | Format-List }
