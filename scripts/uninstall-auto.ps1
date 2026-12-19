[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ShortcutName = 'Antigravity (Auto Proxy).lnk'
)

$shortcut = Join-Path ([Environment]::GetFolderPath('Desktop')) $ShortcutName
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
    if (Test-Path -LiteralPath "$shortcut.bak") {
        Write-Host "[i] Backup retained: $shortcut.bak"
    }
}
