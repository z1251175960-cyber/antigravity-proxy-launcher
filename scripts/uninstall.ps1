<#
.SYNOPSIS
  Remove the Antigravity proxy launcher and restore backed-up shortcuts.
#>
[CmdletBinding()]
param(
    [string]$Target = (Join-Path $env:APPDATA "Antigravity\Antigravity-Proxy.vbs"),
    [string]$ShortcutName = "Antigravity.lnk"
)
$desktopLnk   = Join-Path ([Environment]::GetFolderPath("Desktop")) $ShortcutName
$startMenuLnk = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Antigravity.lnk"

foreach ($lnk in $desktopLnk, $startMenuLnk) {
    if (Test-Path "$lnk.bak") {
        Move-Item "$lnk.bak" $lnk -Force
        Write-Host "[+] Restored $lnk"
    } elseif ((Test-Path $lnk) -and $lnk -eq $desktopLnk) {
        $s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
        if ($s.Arguments -like "*Antigravity-Proxy.vbs*") { Remove-Item $lnk -Force; Write-Host "[+] Removed $lnk" }
    }
}
foreach ($f in $Target, "$Target.bak") {
    if (Test-Path $f) { Remove-Item $f -Force; Write-Host "[+] Removed $f" }
}
Write-Host "[+] Uninstalled. No system settings were changed by the launcher, so nothing else to undo."
