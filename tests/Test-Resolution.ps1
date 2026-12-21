[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'scripts\ProxyLauncher.Common.ps1')
. (Join-Path $PSScriptRoot 'TestSupport.ps1')
. (Join-Path $PSScriptRoot 'LoopbackFixture.ps1')
$start = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$status = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'

$server = Start-LoopbackFixture
try {
    $options = @{ Proxy = $server.Candidate.Uri.AbsoluteUri; ProxyProbeTarget = 'TARGET.test:8443'
        NoConfig = $true; AllowRemoteProxy = $true; ProxyTimeoutMilliseconds = 1250; AsJson = $true }
    $launch = & $start -ValidateOnly @options | ConvertFrom-Json
    Assert ($launch.resultType -eq 'launcher' -and $launch.validateOnly -and $launch.proxyValidation.Ok -and $launch.proxyValidation.Code -eq 'ok') 'successful validate-only evidence'
    Assert ($launch.proxyValidationMode -eq 'protocol_only' -and $server.Requests.Count -eq 1) 'launcher must not repeat resolution handshake'
    Assert ($launch.proxyIdentity -eq (Get-ProxyCandidateIdentity $server.Candidate) -and $launch.proxySources -is [array] -and $launch.proxySourceCount -eq 1) 'endpoint and sources'
    Assert ($launch.proxyEnvironmentVariables -contains 'HTTP_PROXY' -and $launch.proxyEnvironmentVariables -contains 'NO_PROXY') 'process variable metadata'
    $row = & $status -SkipAppCheck @options | ConvertFrom-Json
    Assert ($row.healthy -and $row.proxyValidationOk -and $row.proxyProtocolOk -and $row.proxyProtocolStatusCode -eq 200 -and $row.proxyProtocolCode -eq 'ok') 'successful protocol-only status'
    Assert ($row.proxyValidationMode -eq 'protocol_only' -and $row.proxyValidationReason -eq 'protocol_validated' -and $null -eq $row.proxyListenerValidation -and $row.proxyListenerCount -eq 0) 'no invented listener evidence'
    Assert ($server.Requests.Count -eq 2) 'status must not repeat resolution handshake'
    foreach ($request in $server.Requests.ToArray()) { Assert ($request.StartsWith('CONNECT target.test:8443 HTTP/1.1')) 'actual selected CONNECT target' }
    $options.Remove('AsJson')
    $summary = & $status -SkipAppCheck -Compact @options
    Assert ($summary -match 'healthy=True' -and $summary -match 'code=ok' -and $server.Requests.Count -eq 3) 'compact status consumes one observation'
} finally { Stop-LoopbackFixture $server }

$reply = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 407 {{PASSWORD_n2vrbadr}}`r`n`r`n")
$server = Start-LoopbackFixture -Reply $reply
try {
    $options = @{ Proxy = $server.Candidate.Uri.AbsoluteUri; NoConfig = $true; AllowRemoteProxy = $true; AsJson = $true }
    $row = & $status -SkipAppCheck @options | ConvertFrom-Json
    Assert (-not $row.healthy -and -not $row.proxyValidationOk -and $row.proxyProtocolStatusCode -eq 407 -and $row.proxyProtocolCode -eq 'http_auth_required') 'failed status retains protocol evidence'
    Assert ($row.proxyErrorCode -eq 'proxy_auth_required' -and $row.proxyError -notmatch '{{PASSWORD_n2vrbadr}}' -and $null -eq $row.proxyUrl) 'failed endpoint must not be selected'
    $failedLaunch = & $start -ValidateOnly @options | ConvertFrom-Json
    Assert ($failedLaunch.resultType -eq 'error' -and $failedLaunch.errorCode -eq 'proxy_auth_required' -and $failedLaunch.message -notmatch '{{PASSWORD_n2vrbadr}}') 'authentication error for explicit protocol-only mode'
    $rejected = $false
    try { $null = Resolve-LocalProxy -Proxy $server.Candidate.Uri.AbsoluteUri -AllowRemoteProxy }
    catch { $rejected = $_.Exception.Message -match '^Remote proxy protocol validation failed' }
    Assert ($rejected -and $server.Requests.Count -eq 3) 'plain resolver still throws after one rejected protocol check'
} finally { Stop-LoopbackFixture $server }

& {
    # Model local owner evidence only. Selection, report aggregation and both
    # actual TCP exchanges run through the production functions.
    $bad = Start-LoopbackFixture -Reply $reply
    $good = Start-LoopbackFixture
    try {
        function Get-ProxyCandidates { $bad.Candidate; $good.Candidate }
        function Get-LocalTcpListeners([int]$LocalPort) {
            [pscustomobject]@{ LocalPort = $LocalPort; LocalAddress = '127.0.0.1'; OwningProcess = 123 }
        }
        function Get-ProxyOwnerEvidence([int]$ProcessId) {
            [pscustomobject]@{ Recognized = $true; ProcessName = 'mihomo'; PathMatched = $true; ExecutablePath = 'C:\Test\mihomo.exe'; Reason = 'name_and_path_match' }
        }
        $result = Resolve-LocalProxy -AsResult -IncludeDiscoveryReport -AllowRemoteProxy -ConnectTarget 'test.invalid:8443'
        Assert ($result.Candidate.Port -eq $good.Candidate.Port -and $result.ValidationMode -eq 'listener_and_protocol' -and $result.Validation.OwnerPathVerified) 'Auto always requires a verified listener'
        $report = $result.DiscoveryReport
        Assert ($report.candidateCount -eq 2 -and $report.acceptedCount -eq 1 -and $report.rejectedCount -eq 1 -and $report.hasAcceptedCandidate) 'automatic discovery count and ordering'
        Assert ($report.elapsedMilliseconds -ge 0 -and $report.attempts[0].ordinal -eq 1 -and $report.attempts[0].elapsedMilliseconds -ge 0 -and $report.attempts[0].sourceCount -gt 0) 'report timing, source and order'
        Assert ($report.protocolCodeCounts.http_auth_required -eq 1 -and $report.protocolCodeCounts.ok -eq 1) 'report protocol counts'
        Assert ($report.attempts[0].reusedValidation -and $report.attempts[1].reusedValidation -and $report.attempts[1].ownerProcessId -eq 123) 'report reuses resolution observations including rejection'
        Assert ($good.Requests.Count -eq 1 -and $bad.Requests.Count -eq 1) 'one handshake per candidate across selection and report'
        $explicit = Resolve-LocalProxy -Proxy $good.Candidate.Uri.AbsoluteUri -AsResult -IncludeDiscoveryReport
        Assert ($explicit.Validation.Reason -eq 'validated' -and $explicit.DiscoveryReport.attempts[1].reusedValidation -and $good.Requests.Count -eq 2) 'explicit local selection also reuses validation'
        $bounded = Get-ProxyDiscoveryReport -MaxCandidates 1
        Assert ($bounded.candidatesTruncated -and $bounded.discoveredCandidateCount -eq 2 -and $bounded.candidateCount -eq 1 -and $bounded.allCandidatesRejected) 'bounded report limits additional probes'
        $empty = Get-ProxyDiscoveryReport -Candidates @()
        Assert ($empty.candidateCount -eq 0 -and -not $empty.allCandidatesRejected -and $empty.attempts -is [array]) 'empty discovery report'
    } finally {
        Stop-LoopbackFixture $bad
        Stop-LoopbackFixture $good
    }
}
Write-Host 'Single-pass resolution and status evidence checks passed.'
