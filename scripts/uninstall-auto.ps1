[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ShortcutName = 'Antigravity (Auto Proxy).lnk'
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')

$shortcut = Get-DesktopShortcutPath -ShortcutName $ShortcutName
if (-not (Test-Path -LiteralPath $shortcut)) {
    Write-Host "[=] Shortcut not found: $shortcut"
    return
}

$wsh = New-Object -ComObject WScript.Shell
$existing = $wsh.CreateShortcut($shortcut)
if ($existing.Arguments -notlike '*Start-AntigravityWithCurrentProxy.ps1*') {
    throw "Refusing to remove a shortcut not created by this project: $shortcut"
}

if ($PSCmdlet.ShouldProcess($shortcut, 'Remove dynamic-proxy Antigravity shortcut')) {
    Remove-Item -LiteralPath $shortcut -Force
    Write-Host "[+] Removed: $shortcut"
    $backupDirectory = Split-Path -Path $shortcut -Parent
    $backupName = (Split-Path -Path $shortcut -Leaf) + '.bak*'
    $backups = @(Get-ChildItem -LiteralPath $backupDirectory -Filter $backupName -File -ErrorAction SilentlyContinue)
    if ($backups) { Write-Host ("[i] Backups retained: " + (($backups | ForEach-Object FullName) -join ', ')) }
}
