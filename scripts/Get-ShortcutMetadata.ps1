[CmdletBinding()]
param(
    [string]$ShortcutName = 'Antigravity (Auto Proxy).lnk',
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
$shortcut = Join-Path ([Environment]::GetFolderPath('Desktop')) $ShortcutName
$result = [ordered]@{
    shortcutPath = $shortcut
    exists = [bool](Test-Path -LiteralPath $shortcut -PathType Leaf)
    ownedByProject = $false
    targetPath = $null
    argumentsPresent = $false
}
if ($result.exists) {
    $wsh = New-Object -ComObject WScript.Shell
    $item = $wsh.CreateShortcut($shortcut)
    $result.targetPath = $item.TargetPath
    $result.argumentsPresent = [bool]$item.Arguments
    $result.ownedByProject = $item.Arguments -like '*Start-AntigravityWithCurrentProxy.ps1*'
}
if ($AsJson) { $result | ConvertTo-Json -Depth 3 } else { [pscustomobject]$result | Format-List }
