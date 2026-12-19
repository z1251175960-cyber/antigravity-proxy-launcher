<#
.SYNOPSIS
  Diagnose whether Antigravity's backend can reach Google OAuth directly / via proxy.

.DESCRIPTION
  Reproduces the exact request that fails in the error dialog:
    Post "https://oauth2.googleapis.com/token": dial tcp ...:443: connectex ...
  It tries the endpoint twice - direct and through the proxy - and also reports
  whether the Antigravity processes are running and how they were launched.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\diagnose.ps1 -Proxy http://127.0.0.1:7890
#>
[CmdletBinding()]
param(
    [string]$Proxy = 'Auto',
    [switch]$AllowRemoteProxy
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')

$selected = $null
try {
    $selected = Resolve-LocalProxy -Proxy $Proxy -AllowRemoteProxy:$AllowRemoteProxy
    $Proxy = $selected.Uri.AbsoluteUri.TrimEnd('/')
    Write-Host "== Selected proxy $Proxy ($($selected.Source))"
} catch {
    Write-Warning "No verified proxy available: $($_.Exception.Message)"
    $Proxy = $null
}

$url = "https://oauth2.googleapis.com/token"
$curl = Join-Path $env:WINDIR "System32\curl.exe"
if (-not (Test-Path $curl)) { throw "curl.exe not found (ships with Windows 10 1803+)." }

# curl ignores the Windows system proxy, exactly like Go's net/http in language_server.exe.
# "direct" forces no proxy at all; "proxy" forces the given proxy.
function Test-Endpoint([string]$label, [string[]]$extra) {
    $code = & $curl -s -o NUL -w "%{http_code}" --max-time 8 -X POST -d "x=1" @extra $url 2>$null
    if ($code -and $code -ne "000") {
        # 400 invalid_request == the server answered, the network path works
        Write-Host ("  {0,-8} OK   HTTP {1} (server reachable)" -f $label, $code) -ForegroundColor Green
        return $true
    }
    Write-Host ("  {0,-8} FAIL timeout / connection refused (curl exit {1})" -f $label, $LASTEXITCODE) -ForegroundColor Red
    return $false
}

Write-Host "== POST $url"
$direct  = Test-Endpoint "direct" @("--noproxy", "*")
if ($Proxy) {
    $proxied = Test-Endpoint "proxy"  @("-x", $Proxy)
} else {
    $proxied = $false
    Write-Host "  proxy    FAIL no verified proxy URL" -ForegroundColor Red
}

Write-Host "`n== Persistent proxy variables (User / Machine scope)"
foreach ($n in "HTTP_PROXY","HTTPS_PROXY","ALL_PROXY") {
    foreach ($scope in "User","Machine") {
        $v = [Environment]::GetEnvironmentVariable($n, $scope)
        Write-Host ("  {0,-12} {1,-8} {2}" -f $n, $scope, $(if ($v) { $v } else { "<not set>" }))
    }
}
Write-Host "`n== Antigravity processes"
$procs = Get-CimInstance Win32_Process -Filter "Name='Antigravity.exe' OR Name LIKE 'language_server%'" -ErrorAction SilentlyContinue
if ($procs) {
    $procs | ForEach-Object {
        $parent = Get-CimInstance Win32_Process -Filter "ProcessId=$($_.ParentProcessId)" -ErrorAction SilentlyContinue
        Write-Host ("  {0,-28} pid {1,-6} parent {2}" -f $_.Name, $_.ProcessId, $(if ($parent) { $parent.Name } else { "?" }))
    } | Select-Object -First 12
} else { Write-Host "  (not running)" }

Write-Host "`n== Verdict"
if (-not $direct -and $proxied) {
    Write-Host "  Direct connection is blocked but the proxy works." -ForegroundColor Yellow
    Write-Host "  -> This is exactly the case the launcher fixes. Run install.ps1, quit Antigravity, relaunch from the new shortcut." -ForegroundColor Yellow
} elseif ($direct) {
    Write-Host "  Direct connection works - the sign-in error is probably not a network block." -ForegroundColor Green
} else {
    Write-Host "  Proxy also failed. Check that your proxy client is running and -Proxy has the right port." -ForegroundColor Red
}

