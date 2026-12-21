[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'scripts\ProxyLauncher.Common.ps1')
. (Join-Path $root 'scripts\ProxyDiagnostics.ps1')
. (Join-Path $PSScriptRoot 'TestSupport.ps1')
. (Join-Path $PSScriptRoot 'LoopbackFixture.ps1')
$diagnose = Join-Path $root 'scripts\diagnose.ps1'

foreach ($inputUrl in 'http://example.invalid/','https://@localhost/','https://dummy:private-marker@localhost/',
    'https://localhost:0/','https://private-marker:99999/',"https://localhost/`r`nprivate-marker") {
    $message = ''
    try { $null = ConvertTo-DiagnosticEndpoint $inputUrl } catch { $message = $_.Exception.Message }
    Assert ($message -match 'HTTPS' -and $message -notmatch 'private-marker') 'reject invalid HTTPS endpoints without echo'
}
foreach ($status in '200','403','404','500') {
    Assert ((New-DiagnosticEndpointResult 'direct' $status 0).ok) 'an HTTP reply proves transport reachability'
    Assert (-not (New-DiagnosticEndpointResult 'direct' $status 28).ok) 'nonzero curl exit must override partial HTTP status'
}
foreach ($status in '000','999','200200','200 200','','junk') {
    Assert (-not (New-DiagnosticEndpointResult 'direct' $status 0).ok) 'missing or malformed curl output cannot be a successful request'
}

# Two plaintext fixtures intentionally fail HTTPS after receiving a real
# connection. Count the actual routes instead of trusting curl's arguments.
$server = Start-LoopbackFixture
$target = $null
$saved = @{}
try {
    $target = Start-LoopbackFixture -Scheme https
    $proxy = ConvertTo-ProxyEndpointDisplay $server.Candidate.Uri
    $url = $target.Candidate.Uri.AbsoluteUri + 'hidden-path?key=private-marker#hidden-fragment'
    foreach ($key in 'HTTP_PROXY','HTTPS_PROXY','ALL_PROXY','NO_PROXY') {
        $saved[$key] = [Environment]::GetEnvironmentVariable($key, 'Process')
        [Environment]::SetEnvironmentVariable($key, $proxy, 'Process')
    }
    $env:NO_PROXY = '*'
    $lines = & $diagnose -Proxy $proxy -AllowRemoteProxy -EndpointUrl $url -RequestTimeoutSeconds 3 -ProxyTimeoutMilliseconds 1500 -AsJson
    $report = $lines | ConvertFrom-Json
    Assert ("$lines" -notmatch 'hidden-path|private-marker|hidden-fragment') 'diagnose output must omit sensitive URL parts'
    Assert ($report.resultSchemaVersion -eq 1 -and $report.resultType -eq 'diagnose' -and $report.endpointScheme -eq 'https' -and $report.endpointHost -eq '127.0.0.1') 'diagnostic metadata'
    Assert ($report.endpointPort -eq $target.Candidate.Port -and $report.endpointHasQuery -and $report.endpointHasFragment -and $report.endpointPathLength -gt 0) 'endpoint structure without values'
    Assert ($report.proxyAttempted -and $report.selectedProxyIdentity -eq $proxy -and $report.selectedProxyTransportScheme -eq 'http' -and $report.selectedProxyPort -eq $server.Candidate.Port) 'selected proxy evidence'
    Assert ($target.Requests.Count -eq 1 -and $server.Requests.Count -eq 2) 'exactly one direct request, one proxy probe and one proxied request despite NO_PROXY=*'
    $requests = $server.Requests.ToArray()
    Assert ($requests[0].StartsWith('CONNECT www.googleapis.com:443 ') -and $requests[1].StartsWith("CONNECT 127.0.0.1:$($target.Candidate.Port) ")) 'curl actually sends CONNECT for selected target'
    Assert ($report.endpointResults.Count -eq 2 -and $report.endpointResults[0].label -eq 'direct' -and $report.endpointResults[1].label -eq 'proxy') 'consistent route result order'
    foreach ($row in $report.endpointResults) {
        Assert (-not $row.ok -and $row.curlExitCode -ne 0) 'plaintext fixtures must not be mistaken for valid TLS endpoints'
    }
    Assert ($env:NO_PROXY -eq '*' -and $env:HTTPS_PROXY -eq $proxy) 'curl must not change parent proxy settings'
} finally {
    foreach ($key in $saved.Keys) { [Environment]::SetEnvironmentVariable($key, $saved[$key], 'Process') }
    Stop-LoopbackFixture $server
    if ($target) { Stop-LoopbackFixture $target }
}
Write-Host 'Diagnostic route isolation, URL redaction and curl result checks passed.'
