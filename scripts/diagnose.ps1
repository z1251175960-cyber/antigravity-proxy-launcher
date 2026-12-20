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
    [switch]$AllowRemoteProxy,
    [switch]$AsJson,
    [string]$EndpointUrl = 'https://oauth2.googleapis.com/token',
    [int]$RequestTimeoutSeconds = 8,
    [int]$ProxyTimeoutMilliseconds = 1500
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')

try { $endpoint = [Uri]$EndpointUrl } catch { throw "EndpointUrl is not a valid absolute URL: $EndpointUrl" }
if (-not $endpoint.IsAbsoluteUri -or $endpoint.Scheme -ne 'https' -or [string]::IsNullOrWhiteSpace($endpoint.Host)) {
    throw 'EndpointUrl must be an absolute HTTPS URL.'
}
if ($RequestTimeoutSeconds -lt 1 -or $RequestTimeoutSeconds -gt 60) {
    throw 'RequestTimeoutSeconds must be between 1 and 60.'
}
$ProxyTimeoutMilliseconds = Assert-ProxyTimeoutMilliseconds -TimeoutMilliseconds $ProxyTimeoutMilliseconds

$selected = $null
$proxyDiscoveryError = $null
try {
    $selected = Resolve-LocalProxy -Proxy $Proxy -AllowRemoteProxy:$AllowRemoteProxy -TimeoutMilliseconds $ProxyTimeoutMilliseconds
    $Proxy = ConvertTo-ProxyEndpointDisplay -Uri $selected.Uri
    if (-not $AsJson) { Write-Host "== Selected proxy $Proxy ($($selected.Source))" }
} catch {
    $proxyDiscoveryError = $_.Exception.Message
    if (-not $AsJson) { Write-Warning "No verified proxy available: $proxyDiscoveryError" }
    $Proxy = $null
}

$url = $endpoint.AbsoluteUri
$curl = Join-Path $env:WINDIR "System32\curl.exe"
if (-not (Test-Path $curl)) { throw "curl.exe not found (ships with Windows 10 1803+)." }

# curl ignores the Windows system proxy, exactly like Go's net/http in language_server.exe.
# "direct" forces no proxy at all; "proxy" forces the given proxy.
function Test-Endpoint([string]$label, [string[]]$extra) {
    $code = & $curl -s -o NUL -w "%{http_code}" --max-time $RequestTimeoutSeconds -X POST -d "x=1" @extra $url 2>$null
    $exitCode = $LASTEXITCODE
    $ok = [bool]($code -and $code -ne "000")
    $script:endpointResults += [pscustomobject]@{ label = $label; ok = $ok; httpStatus = [string]$code; curlExitCode = $exitCode }
    if ($AsJson) { return $ok }
    if ($code -and $code -ne "000") {
        # 400 invalid_request == the server answered, the network path works
        Write-Host ("  {0,-8} OK   HTTP {1} (server reachable)" -f $label, $code) -ForegroundColor Green
        return $true
    }
    Write-Host ("  {0,-8} FAIL timeout / connection refused (curl exit {1})" -f $label, $LASTEXITCODE) -ForegroundColor Red
    return $false
}

$script:endpointResults = @()
if (-not $AsJson) { Write-Host "== POST $url" }
$direct  = Test-Endpoint "direct" @("--noproxy", "*")
if ($Proxy) {
    $proxied = Test-Endpoint "proxy"  @("-x", $Proxy)
} else {
    $proxied = $false
    $script:endpointResults += [pscustomobject]@{ label = 'proxy'; ok = $false; httpStatus = ''; curlExitCode = $null; detail = 'no verified proxy URL' }
    if (-not $AsJson) { Write-Host "  proxy    FAIL no verified proxy URL" -ForegroundColor Red }
}

$procs = Get-CimInstance Win32_Process -Filter "Name='Antigravity.exe' OR Name LIKE 'language_server%'" -ErrorAction SilentlyContinue
$processRows = @()
if ($procs) {
    $processRows = @($procs | ForEach-Object {
        $parent = Get-CimInstance Win32_Process -Filter "ProcessId=$($_.ParentProcessId)" -ErrorAction SilentlyContinue
        [pscustomobject]@{ name = $_.Name; pid = $_.ProcessId; parent = if ($parent) { $parent.Name } else { '?' } }
    } | Select-Object -First 12)
}

$persistent = @('HTTP_PROXY','HTTPS_PROXY','ALL_PROXY') | ForEach-Object {
    $name = $_
    [pscustomobject]@{
        name = $name
        userPresent = [bool][Environment]::GetEnvironmentVariable($name, 'User')
        machinePresent = [bool][Environment]::GetEnvironmentVariable($name, 'Machine')
    }
}

$verdict = if (-not $direct -and $proxied) { 'direct_blocked_proxy_works' } elseif ($direct) { 'direct_works' } else { 'direct_and_proxy_failed' }
if ($AsJson) {
    [pscustomobject]@{
        resultSchemaVersion = 1
        resultType = 'diagnose'
        url = $url
        endpointScheme = $endpoint.Scheme
        endpointHost = $endpoint.DnsSafeHost
        endpointPort = $endpoint.Port
        endpointPathLength = $endpoint.AbsolutePath.Length
        endpointHasQuery = [bool]$endpoint.Query
        endpointHasFragment = [bool]$endpoint.Fragment
        requestTimeoutSeconds = $RequestTimeoutSeconds
        proxyTimeoutMilliseconds = $ProxyTimeoutMilliseconds
        selectedProxy = $Proxy
        selectedProxySource = if ($selected) { $selected.Source } else { $null }
        selectedProxyIdentity = if ($selected) { Get-ProxyCandidateIdentity -Candidate $selected } else { $null }
        selectedProxyTransportScheme = if ($selected) { $selected.Uri.Scheme } else { $null }
        selectedProxyPort = if ($selected) { $selected.Port } else { $null }
        proxyDiscoveryError = $proxyDiscoveryError
        endpointResults = $script:endpointResults
        persistentProxyVariables = $persistent
        processes = $processRows
        verdict = $verdict
    } | ConvertTo-Json -Depth 6
    return
}

Write-Host "`n== Persistent proxy variables (presence only; values are intentionally redacted)"
$persistent | ForEach-Object { Write-Host ("  {0,-12} User={1,-5} Machine={2,-5}" -f $_.name, $_.userPresent, $_.machinePresent) }
Write-Host "`n== Antigravity processes"
if ($processRows) { $processRows | ForEach-Object { Write-Host ("  {0,-28} pid {1,-6} parent {2}" -f $_.name, $_.pid, $_.parent) } }
else { Write-Host "  (not running)" }

Write-Host "`n== Verdict"
if ($verdict -eq 'direct_blocked_proxy_works') {
    Write-Host "  Direct connection is blocked but the proxy works." -ForegroundColor Yellow
    Write-Host "  -> This is exactly the case the launcher fixes. Run install.ps1, quit Antigravity, relaunch from the new shortcut." -ForegroundColor Yellow
} elseif ($verdict -eq 'direct_works') {
    Write-Host "  Direct connection works - the sign-in error is probably not a network block." -ForegroundColor Green
} else {
    Write-Host "  Proxy also failed. Check that your proxy client is running and -Proxy has the right port." -ForegroundColor Red
}

