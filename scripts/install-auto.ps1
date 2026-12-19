[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ShortcutName = 'Antigravity (Auto Proxy).lnk',
    [string]$AppPath = (Join-Path $env:LOCALAPPDATA 'Programs\Antigravity\Antigravity.exe'),
    [switch]$ReplaceExisting
)

$ErrorActionPreference = 'Stop'
$launcher = Join-Path $PSScriptRoot 'Start-AntigravityWithCurrentProxy.ps1'
if (-not (Test-Path -LiteralPath $launcher -PathType Leaf)) { throw "Launcher not found: $launcher" }
if (-not (Test-Path -LiteralPath $AppPath -PathType Leaf)) { throw "Antigravity.exe not found: $AppPath" }

$desktop = [Environment]::GetFolderPath('Desktop')
$shortcut = Join-Path $desktop $ShortcutName
if ((Test-Path -LiteralPath $shortcut) -and -not $ReplaceExisting) {
    throw "Shortcut already exists: $shortcut (use -ReplaceExisting to back it up and replace it)."
}

if ($PSCmdlet.ShouldProcess($shortcut, 'Create dynamic-proxy Antigravity shortcut')) {
    $wsh = New-Object -ComObject WScript.Shell
    if (Test-Path -LiteralPath $shortcut) { Copy-Item -LiteralPath $shortcut -Destination "$shortcut.bak" -Force }
    $s = $wsh.CreateShortcut($shortcut)
    $s.TargetPath = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $s.Arguments = '-NoLogo -NoProfile -ExecutionPolicy Bypass -File "' + $launcher + '" -Proxy Auto'
    $s.WorkingDirectory = Split-Path -Path $launcher -Parent
    $s.IconLocation = "$AppPath,0"
    $s.Description = 'Antigravity with a verified per-process local proxy'
    $s.Save()
    Write-Host "[+] Created: $shortcut"
    Write-Host '[!] Fully quit Antigravity before using this shortcut; it will not force-close an existing instance.'
}
