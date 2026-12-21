<#
.SYNOPSIS
  Diagnose whether Antigravity's backend can reach Google OAuth directly / via proxy.

.DESCRIPTION
  Sends a synthetic POST without credentials. An HTTP error still proves
  endpoint reachability if curl completed; this is not an OAuth login test.
  Paths, queries, fragments, response bodies and credentials are not printed.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\diagnose.ps1 -Proxy http://127.0.0.1:7890
#>
[CmdletBinding()]
param(
    [string]$Proxy = 'Auto',
    [ValidateSet('Both','Proxy','Direct')] [string]$Route = 'Both',
    [switch]$AllowRemoteProxy,
    [switch]$RequireOwnerPath,
    [ValidateSet('All','Environment','Windows','Clash','Listeners')] [string]$DiscoverySource = 'All',
    [ValidateRange(1,1024)] [int]$DiscoveryMaxCandidates = 256,
    [ValidateScript({ $_ -eq 0 -or ($_ -ge 100 -and $_ -le 120000) })] [int]$DiscoveryBudgetMilliseconds = 0,
    [switch]$UseEndpointAsProbe,
    [string]$ProxyProbeTarget = 'www.googleapis.com:443',
    [switch]$AsJson,
    [switch]$Shareable,
    [switch]$SkipProcessCheck,
    [string]$EndpointUrl = 'https://oauth2.googleapis.com/token',
    [ValidateSet('Post','Head')] [string]$Method = 'Post',
    [int]$RequestTimeoutSeconds = 8,
    [int]$ProxyTimeoutMilliseconds = 1500,
    [string]$ConfigPath = ''
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')

. (Join-Path $PSScriptRoot 'ProxyDiagnostics.ps1')

if ($Shareable) { $AsJson = $true; $SkipProcessCheck = $true }
# Diagnostics never auto-load a profile. An explicit file defaults to the
# proxied route so that checking it cannot silently add a direct request.
$fromProfile = $PSBoundParameters.ContainsKey('ConfigPath')
if ($fromProfile) {
    $conflict = $PSBoundParameters.ContainsKey('Route') -and $Route -eq 'Direct'
    try {
        if ($conflict) { throw 'A direct-only route cannot use a proxy profile.' }
        $cfg = Read-LauncherConfig -Path $ConfigPath -Required
        if (-not $PSBoundParameters.ContainsKey('Route')) { $Route = 'Proxy' }
        if (-not $PSBoundParameters.ContainsKey('Proxy')) { $Proxy = $cfg.Proxy }
        if (-not $PSBoundParameters.ContainsKey('AllowRemoteProxy')) { $AllowRemoteProxy = $cfg.AllowRemoteProxy }
        if (-not $PSBoundParameters.ContainsKey('RequireOwnerPath')) { $RequireOwnerPath = $cfg.RequireOwnerPath }
        if (-not $PSBoundParameters.ContainsKey('DiscoverySource')) { $DiscoverySource = $cfg.DiscoverySource }
        if (-not $PSBoundParameters.ContainsKey('DiscoveryMaxCandidates')) { $DiscoveryMaxCandidates = $cfg.DiscoveryMaxCandidates }
        if (-not $PSBoundParameters.ContainsKey('DiscoveryBudgetMilliseconds')) { $DiscoveryBudgetMilliseconds = $cfg.DiscoveryBudgetMilliseconds }
        if (-not $PSBoundParameters.ContainsKey('ProxyTimeoutMilliseconds')) { $ProxyTimeoutMilliseconds = $cfg.ProxyTimeoutMilliseconds }
        if (-not $PSBoundParameters.ContainsKey('ProxyProbeTarget')) { $ProxyProbeTarget = $cfg.ProxyProbeTarget }
        Assert-LauncherOwnerPolicy $Proxy $RequireOwnerPath $AllowRemoteProxy
        if (-not $PSBoundParameters.ContainsKey('Proxy') -and $Proxy -ine 'Auto') {
            $null = ConvertTo-ProxyUri -Proxy $Proxy -AllowRemote:$AllowRemoteProxy
        }
    } catch {
        $message = if ($conflict) { 'ConfigPath cannot be combined with a direct-only route.' } else { 'Cannot use the requested diagnostic profile.' }
        if (-not $AsJson) { throw $message }
        [pscustomobject]@{
            resultSchemaVersion = 1
            resultType = 'error'
            operation = 'diagnose'
            errorCode = if ($conflict) { 'mode_conflict' } else { Get-LauncherErrorCode $_.Exception.Message }
            errorContext = if ($conflict) { 'route' } else { Get-LauncherConfigurationErrorContext $_.Exception.Message }
            message = $message
        } | ConvertTo-Json
        exit 1
    }
}
try {
    $endpoint = ConvertTo-DiagnosticEndpoint $EndpointUrl
    if ($RequestTimeoutSeconds -lt 1 -or $RequestTimeoutSeconds -gt 60) {
        throw 'RequestTimeoutSeconds must be between 1 and 60.'
    }
    $ProxyTimeoutMilliseconds = Assert-ProxyTimeoutMilliseconds -TimeoutMilliseconds $ProxyTimeoutMilliseconds
} catch {
    if (-not $AsJson) { throw }
    $code = 'diagnostic_input_invalid'
    $message = 'Invalid diagnostic input.'
    switch -Regex ($_.Exception.Message) {
        '^EndpointUrl' { $code = 'endpoint_invalid'; $message = 'EndpointUrl must be a valid HTTPS URL without credentials.' }
        '^RequestTimeoutSeconds' { $code = 'request_timeout_invalid'; $message = 'RequestTimeoutSeconds must be between 1 and 60.' }
        '^(Proxy)?TimeoutMilliseconds' { $code = 'timeout_invalid'; $message = 'ProxyTimeoutMilliseconds must be between 100 and 10000.' }
    }
    [pscustomobject]@{
        resultSchemaVersion = 1
        resultType = 'error'
        operation = 'diagnose'
        errorCode = $code
        message = $message
    } | ConvertTo-Json
    exit 1
}
$selected = $null
$proxyDiscoveryError = $null
$probeTarget = $null
$probeSummary = $null
$selectionAttempts = 0
if ($Route -eq 'Direct') { $Proxy = $null }
else {
    try {
        if ($UseEndpointAsProbe -and $PSBoundParameters.ContainsKey('ProxyProbeTarget')) {
            throw 'ProxyProbeTarget cannot be combined with UseEndpointAsProbe.'
        }
        if ($UseEndpointAsProbe) { $ProxyProbeTarget = Get-DiagnosticProbeTarget $endpoint }
        $probeTarget = ConvertTo-ProxyProbeTarget $ProxyProbeTarget
        $selectionOptions = @{
            Proxy = $Proxy
            AllowRemoteProxy = $AllowRemoteProxy
            RequireOwnerPath = $RequireOwnerPath
            DiscoverySource = $DiscoverySource
            DiscoveryMaxCandidates = $DiscoveryMaxCandidates
            DiscoveryBudgetMilliseconds = $DiscoveryBudgetMilliseconds
            ConnectTarget = $probeTarget
            TimeoutMilliseconds = $ProxyTimeoutMilliseconds
        }
        $resolution = Resolve-LocalProxy @selectionOptions -AsResult
        $selectionAttempts = $resolution.SelectionAttempts
        $probeSummary = Get-ProxyProbeSummary $resolution.Validation
        if ($resolution.Error) { throw $resolution.Error }
        $selected = $resolution.Candidate
        $Proxy = ConvertTo-ProxyEndpointDisplay -Uri $selected.Uri
        if (-not $AsJson) { Write-Host "== Selected proxy $Proxy ($($selected.Source))" }
    } catch {
        $proxyDiscoveryError = $_.Exception.Message
        if (-not $AsJson) { Write-Warning "No verified proxy available: $proxyDiscoveryError" }
        $Proxy = $null
    }
}
$authority = Get-DiagnosticAuthority $endpoint
$displayUrl = $authority.url
if (-not $AsJson) { Write-Host "== $($Method.ToUpperInvariant()) to $displayUrl (path and query omitted)" }
$directResult = if ($Route -eq 'Proxy') {
    New-SkippedDiagnosticRoute direct not_requested
} else {
    Measure-DiagnosticRoute -Method $Method -Endpoint $endpoint -TimeoutSeconds $RequestTimeoutSeconds
}
$proxyResult = if ($Route -eq 'Direct') {
    New-SkippedDiagnosticRoute proxy not_requested
} elseif ($Proxy) {
    Measure-DiagnosticRoute -Method $Method -Endpoint $endpoint -ProxyUrl $Proxy -TimeoutSeconds $RequestTimeoutSeconds
} else {
    New-SkippedDiagnosticRoute proxy proxy_unavailable
}
$endpointResults = @($directResult, $proxyResult)
$direct = $directResult.ok
$proxied = $proxyResult.ok
if (-not $AsJson) {
    foreach ($result in $endpointResults) {
        if ($result.ok) {
            Write-Host ("  {0,-8} OK   HTTP {1} (server reachable)" -f $result.label, $result.httpStatus) -ForegroundColor Green
        } elseif (-not $result.attempted) {
            Write-Host ("  {0,-8} SKIP {1}" -f $result.label, $result.detail) -ForegroundColor Yellow
        } else {
            Write-Host ("  {0,-8} FAIL HTTP {1} (curl exit {2})" -f $result.label, $result.httpStatus, $result.curlExitCode) -ForegroundColor Red
        }
    }
}

$processSnapshot = Get-DiagnosticProcessSnapshot -Skip:$SkipProcessCheck
$processRows = $processSnapshot.rows
$persistent = @('HTTP_PROXY','HTTPS_PROXY','ALL_PROXY') | ForEach-Object {
    $name = $_
    [pscustomobject]@{
        name = $name
        userPresent = [bool][Environment]::GetEnvironmentVariable($name, 'User')
        machinePresent = [bool][Environment]::GetEnvironmentVariable($name, 'Machine')
    }
}

$routeVerdict = Get-DiagnosticVerdict $directResult $proxyResult
$verdict = if ($Route -ne 'Both' -or $directResult.state -eq 'unavailable' -or $proxyResult.state -eq 'unavailable') { $routeVerdict } elseif (-not $proxyResult.attempted -and -not $direct) { 'direct_failed_proxy_skipped' } elseif (-not $direct -and $proxied) { 'direct_blocked_proxy_works' } elseif ($direct) { 'direct_works' } else { 'direct_and_proxy_failed' }
if ($AsJson) {
    $report = [pscustomobject]@{
        version = Get-LauncherVersion
        resultSchemaVersion = 1
        resultType = 'diagnose'
        url = $displayUrl
        route = $Route.ToLowerInvariant()
        configLoaded = [bool]$fromProfile
        directAttempted = $directResult.attempted
        proxyAttempted = $proxyResult.attempted
        endpointScheme = $endpoint.Scheme
        endpointHost = $authority.hostName
        endpointPort = $endpoint.Port
        endpointPathLength = $endpoint.AbsolutePath.Length
        endpointHasQuery = [bool]$endpoint.Query
        endpointHasFragment = [bool]$endpoint.Fragment
        requestMethod = $Method.ToUpperInvariant()
        requestTimeoutSeconds = $RequestTimeoutSeconds
        proxyTimeoutMilliseconds = $ProxyTimeoutMilliseconds
        probeTarget = $probeTarget
        proxyProbe = $probeSummary
        selectionAttempts = $selectionAttempts
        selectedProxy = if ($selected) { $Proxy } else { $null }
        selectedProxySource = if ($selected) { $selected.Source } else { $null }
        selectedProxyIdentity = if ($selected) { Get-ProxyCandidateIdentity -Candidate $selected } else { $null }
        selectedProxyTransportScheme = if ($selected) { $selected.Uri.Scheme } else { $null }
        selectedProxyPort = if ($selected) { $selected.Port } else { $null }
        proxyDiscoveryError = $proxyDiscoveryError
        proxyDiscoveryErrorCode = Get-LauncherErrorCode $proxyDiscoveryError
        endpointResults = $endpointResults
        persistentProxyVariables = $persistent
        processes = $processRows
        processState = $processSnapshot.state
        processesTruncated = $processSnapshot.truncated
        routeVerdict = $routeVerdict
        verdict = $verdict
    }
    if ($Shareable) { $report = Get-ShareableDiagnostic $report }
    $report | ConvertTo-Json -Depth 6
    return
}

Write-Host "`n== Persistent proxy variables (presence only; values are intentionally redacted)"
$persistent | ForEach-Object { Write-Host ("  {0,-12} User={1,-5} Machine={2,-5}" -f $_.name, $_.userPresent, $_.machinePresent) }
Write-Host "`n== Antigravity processes"
if ($processRows) { $processRows | ForEach-Object { Write-Host ("  {0,-28} pid {1,-6} parent {2}" -f $_.name, $_.pid, $_.parent) } }
elseif ($processSnapshot.state -eq 'complete') { Write-Host "  (not running)" }
else { Write-Host "  ($($processSnapshot.state))" }

Write-Host "`n== Verdict"
if ($routeVerdict -eq 'no_route_attempted') {
    Write-Host '  No endpoint requests were attempted. Check the selected route and proxy settings.' -ForegroundColor Yellow
} elseif ($Route -ne 'Both') {
    Write-Host "  $routeVerdict (only the requested route was checked)."
} elseif ($verdict -eq 'direct_blocked_proxy_works') {
    Write-Host "  The direct request failed, but the proxied request reached the endpoint." -ForegroundColor Yellow
    Write-Host "  -> Try the process-only launcher after quitting Antigravity." -ForegroundColor Yellow
} elseif ($verdict -eq 'direct_works') {
    Write-Host "  The direct request reached the endpoint. This does not verify sign-in." -ForegroundColor Green
} else {
    Write-Host "  No route succeeded. Check your proxy client and the configured endpoint." -ForegroundColor Red
}

