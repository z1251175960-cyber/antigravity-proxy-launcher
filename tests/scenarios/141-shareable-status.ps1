# Create a minimal status report for support requests

$cmd = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
function Summary-Status([hashtable]$Options) {
    $raw = & $cmd -Shareable @Options
    Check ("$raw" -notmatch 'private-fixture|www.googleapis.com|127\.0\.0\.1|executablePath')
    $raw | ConvertFrom-Json
}

Scenario 'Provide a minimal status document with independent app and proxy error codes' {
    $r = Summary-Status @{NoConfig=$true;Proxy='invalid';AppPath='private-fixture'}
    Equal $r.resultType 'status_summary'
    Equal $r.appErrorCode 'app_path_invalid'
    Equal $r.proxyErrorCode 'proxy_url_invalid'
    Equal $r.healthy $false
}

Scenario 'Hide a missing configuration filename while retaining its context' {
    $r = Summary-Status @{ConfigPath=(Join-Path $temp 'private-fixture.json');SkipAppCheck=$true}
    Equal $r.configurationValid $false
    Equal $r.configErrorContext 'missing_configuration'
    Equal $r.proxyErrorCode $null
}

Scenario 'Do not include explicit remote hostnames or bypass tokens in rejected status' {
    $r = Summary-Status @{NoConfig=$true;Proxy='private-fixture.invalid:8080';AdditionalNoProxy='private-fixture.test';ChromiumBypassList='private-fixture';SkipAppCheck=$true}
    Equal $r.proxyErrorCode 'proxy_url_invalid'
    Check (-not $r.PSObject.Properties['chromiumBypassList'])
}

Scenario 'Exclude private check targets even if provided in a valid profile' {
    $p = Join-Path $temp 'private-fixture.json'
    [IO.File]::WriteAllText($p,'{"ProxyProbeTarget":"private-fixture.test:443","Arguments":"--private-fixture"}')
    $r = Summary-Status @{ConfigPath=$p;Proxy='invalid';SkipAppCheck=$true}
    Equal $r.configurationValid $true
    Equal $r.healthScope 'proxy_only'
}

Scenario 'Keep sharing compatible with an offline check while disallowing compact text' {
    $r = Summary-Status @{NoConfig=$true;ConfigOnly=$true}
    Equal $r.resultType 'configuration'
    Reject { & $cmd -Compact -Shareable -NoConfig } 'either'
}

Scenario 'Project discovery counts rather than copying per-attempt evidence' {
    $r = & $cmd -NoConfig -SkipAppCheck -Proxy invalid -AsJson | ConvertFrom-Json
    $r.discoveryReport = [pscustomobject]@{stopReason='budget';discoveredCandidateCount=5;candidateCount=2;acceptedCount=1;unattemptedCount=3;attempts=@('private-fixture')}
    $summary = Get-ShareableProxyStatus $r
    Equal $summary.discovery.omitted 3
    Equal $summary.discovery.stopReason 'budget'
    Check (($summary | ConvertTo-Json -Depth 5) -notmatch 'private-fixture|attempts":\[')
}

Scenario 'Handle a failed discovery report without copying its exception text' {
    $r = & $cmd -NoConfig -SkipAppCheck -Proxy invalid -AsJson | ConvertFrom-Json
    $r.discoveryReport = [pscustomobject]@{error='private-fixture';attempts=@()}
    $s = Get-ShareableProxyStatus $r
    Equal $s.discovery $null
    Check (($s|ConvertTo-Json) -notmatch 'private-fixture')
}

Scenario 'Preserve health and transport scope from a successful loopback check' {
    $f = Start-LoopbackFixture -Scheme socks5
    try {
        $r = Summary-Status @{NoConfig=$true;Proxy=$f.Candidate.Uri.AbsoluteUri;AllowRemoteProxy=$true;SkipAppCheck=$true}
        Equal $r.healthy $true
        Equal $r.probeScope 'socks5_greeting'
        Equal $r.proxyValidationMode 'protocol_only'
        Equal $f.Requests.Count 1
    } finally { Stop-LoopbackFixture $f }
}

Scenario 'Keep a rejected HTTP status and authentication category in a support report' {
    $f = Start-LoopbackFixture -Reply ([Text.Encoding]::ASCII.GetBytes("HTTP/1.1 407 private-fixture`r`n`r`n"))
    try {
        $r = Summary-Status @{NoConfig=$true;Proxy=$f.Candidate.Uri.AbsoluteUri;AllowRemoteProxy=$true;SkipAppCheck=$true}
        Equal $r.proxyProtocolStatus 407
        Equal $r.proxyErrorCode 'proxy_auth_required'
        Equal $r.healthy $false
    } finally { Stop-LoopbackFixture $f }
}

Scenario 'Keep the wildcard disclosure boolean without the configured domain list' {
    $r = Summary-Status @{NoConfig=$true;Proxy='invalid';SkipAppCheck=$true;AdditionalNoProxy='private-fixture.test,*'}
    Equal $r.noProxyHasWildcard $true
    foreach ($key in 'appPath','configPath','proxyUrl','proxySources','proxyProbeTarget','persistentProxyVariables') {
        Check (-not $r.PSObject.Properties[$key])
    }
}
