<#
.SYNOPSIS
  Install the Antigravity per-app proxy launcher (VBS + desktop shortcut).

.DESCRIPTION
  1. Locates Antigravity.exe
  2. Checks that the local proxy port is listening
  3. Writes Antigravity-Proxy.vbs with your proxy filled in
  4. Creates a desktop shortcut that starts Antigravity through the VBS

  Nothing is written to system or user environment variables.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\install.ps1
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\install.ps1 -Proxy http://127.0.0.1:10809
#>
[CmdletBinding()]
param(
    [string]$Proxy = "http://127.0.0.1:7890",
    [string]$AppDir = "",
    [string]$ExtraArgs = "",
    [string]$Target = (Join-Path $env:APPDATA "Antigravity\Antigravity-Proxy.vbs"),
    [string]$ShortcutName = "Antigravity.lnk",
    [switch]$NoShortcut,
    [switch]$ReplaceStartMenu,
    [switch]$SkipProxyCheck
)

$ErrorActionPreference = "Stop"
function Info($m) { Write-Host "[*] $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "[+] $m" -ForegroundColor Green }
function Warn($m) { Write-Host "[!] $m" -ForegroundColor Yellow }

# ---------- validate proxy ----------
if ($Proxy -match '"') { throw "Proxy must not contain double quotes." }
if ($Proxy -notmatch '^(https?|socks5h?)://[^:/\s]+:\d+/?$') {
    throw "Proxy should look like http://127.0.0.1:7890 (got '$Proxy')."
}
$uri = [Uri]$Proxy

# ---------- locate Antigravity ----------
if (-not $AppDir) {
    $candidates = @(
        "$env:LOCALAPPDATA\Programs\antigravity",
        "$env:LOCALAPPDATA\Programs\Antigravity",
        "$env:ProgramFiles\Antigravity",
        "$env:ProgramFiles\Google\Antigravity"
    )
    $AppDir = $candidates | Where-Object { Test-Path (Join-Path $_ "Antigravity.exe") } | Select-Object -First 1
}
if (-not $AppDir -or -not (Test-Path (Join-Path $AppDir "Antigravity.exe"))) {
    throw "Antigravity.exe not found. Pass -AppDir 'D:\path\to\antigravity'."
}
$exe = Join-Path $AppDir "Antigravity.exe"
Ok "Antigravity found: $exe"

# ---------- check proxy port ----------
if (-not $SkipProxyCheck) {
    $tcp = New-Object Net.Sockets.TcpClient
    try {
        $ar = $tcp.BeginConnect($uri.Host, $uri.Port, $null, $null)
        if ($ar.AsyncWaitHandle.WaitOne(2000) -and $tcp.Connected) {
            Ok "Proxy port $($uri.Host):$($uri.Port) is listening"
        } else {
            Warn "Proxy port $($uri.Host):$($uri.Port) is NOT reachable. Start your proxy client, or pass -Proxy with the right port."
        }
    } finally { $tcp.Close() }
}

# ---------- keep existing launch args (e.g. --remote-debugging-port=0) ----------
$wsh = New-Object -ComObject WScript.Shell
$startMenuLnk = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Antigravity.lnk"
if (-not $PSBoundParameters.ContainsKey('ExtraArgs')) {
    $ExtraArgs = ""
    if (Test-Path $startMenuLnk) {
        $sm = $wsh.CreateShortcut($startMenuLnk)
        if ($sm.TargetPath -like "*Antigravity.exe" -and $sm.Arguments) {
            $ExtraArgs = $sm.Arguments
            Info "Reusing args from Start Menu shortcut: $ExtraArgs"
        }
    }
}
if ($ExtraArgs -match '"') { throw "ExtraArgs must not contain double quotes." }

# ---------- render VBS ----------
$template = Join-Path $PSScriptRoot "Antigravity-Proxy.vbs"
if (-not (Test-Path $template)) { throw "Template not found: $template" }
$vbs = Get-Content $template -Raw
$vbs = $vbs -replace '(?m)^Const PROXY\s*=\s*"[^"]*"',      ('Const PROXY      = "' + $Proxy + '"')
$vbs = $vbs -replace '(?m)^Const APP_DIR\s*=\s*"[^"]*"',    ('Const APP_DIR    = "' + $AppDir + '"')
$vbs = $vbs -replace '(?m)^Const EXTRA_ARGS\s*=\s*"[^"]*"', ('Const EXTRA_ARGS = "' + $ExtraArgs + '"')

$dir = Split-Path $Target -Parent
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
if (Test-Path $Target) {
    Copy-Item $Target "$Target.bak" -Force
    Info "Existing launcher backed up to $Target.bak"
}
# WSH reads ANSI; the script is pure ASCII so Default encoding is safe
[IO.File]::WriteAllText($Target, $vbs, [Text.Encoding]::Default)
Ok "Launcher written: $Target"

# ---------- shortcuts ----------
function New-LauncherShortcut([string]$path) {
    $s = $wsh.CreateShortcut($path)
    $s.TargetPath       = "$env:WINDIR\System32\wscript.exe"
    $s.Arguments        = '"' + $Target + '"'
    $s.WorkingDirectory = $AppDir
    $s.IconLocation     = "$exe,0"
    $s.Description      = "Antigravity (per-app proxy $Proxy)"
    $s.Save()
}

if (-not $NoShortcut) {
    $desktop = [Environment]::GetFolderPath("Desktop")
    $lnk = Join-Path $desktop $ShortcutName
    if (Test-Path $lnk) { Copy-Item $lnk "$lnk.bak" -Force }
    New-LauncherShortcut $lnk
    Ok "Desktop shortcut: $lnk"
}
if ($ReplaceStartMenu -and (Test-Path $startMenuLnk)) {
    Copy-Item $startMenuLnk "$startMenuLnk.bak" -Force
    New-LauncherShortcut $startMenuLnk
    Ok "Start Menu shortcut replaced (backup: $startMenuLnk.bak)"
}

Write-Host ""
Ok "Done."
Warn "IMPORTANT: fully quit Antigravity first (tray icon -> Quit, or Task Manager),"
Warn "then start it from the new shortcut. A still-running instance would not get the proxy."
