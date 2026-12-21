# Provide a shareable diagnostic summary without machine or endpoint identifiers

$cmd = Join-Path $root 'scripts\diagnose.ps1'
function Summary-Input {
    $row = New-DiagnosticEndpointResult direct 403 0
    $row | Add-Member NoteProperty newProperty 'private-fixture'
    [pscustomobject]@{
        version='1.0.0'; requestMethod='POST';route='both';routeVerdict='direct_only_reachable'
        url='https://private-fixture.invalid';selectedProxy='private-fixture';endpointHost='private-fixture'
        selectedProxyTransportScheme='https';proxyProbe=[pscustomobject]@{scope='proxy_tls';other='private-fixture'}
        proxyDiscoveryErrorCode='proxy_tls_failed';proxyDiscoveryError='private-fixture'
        endpointResults=@($row,(New-SkippedDiagnosticRoute proxy proxy_unavailable))
        processes=@('private-fixture');persistentProxyVariables=@('private-fixture');future='private-fixture'
    }
}

Scenario 'Exclude endpoint details, system metadata and unknown fields by construction' {
    $r = Get-ShareableDiagnostic (Summary-Input)
    Equal $r.resultType 'diagnose_summary'
    Check (($r | ConvertTo-Json -Depth 6) -notmatch 'private-fixture|persistentProxyVariables|processes|future')
}

Scenario 'Retain human-actionable failure codes rather than free-text details' {
    $r = Get-ShareableDiagnostic (Summary-Input)
    Equal $r.proxyDiscoveryErrorCode 'proxy_tls_failed'
    Equal $r.transport 'https'
    Equal $r.probeScope 'proxy_tls'
    Check (-not $r.PSObject.Properties['proxyDiscoveryError'])
}

Scenario 'Preserve route order, HTTP evidence and skip reason codes' {
    $r = Get-ShareableDiagnostic (Summary-Input)
    Equal @($r.endpointResults.label) @('direct','proxy')
    Equal $r.endpointResults[0].httpStatus '403'
    Equal $r.endpointResults[1].code 'proxy_unavailable'
}

Scenario 'Do not share newly added nested fields or mutable source rows' {
    $old = Summary-Input
    $r = Get-ShareableDiagnostic $old
    $r.endpointResults[0].state = 'changed'
    Equal $old.endpointResults[0].state 'reachable'
    Check (-not $r.endpointResults[0].PSObject.Properties['newProperty'])
}

Scenario 'Keep a null probe scope when the endpoint was never selected' {
    $old = Summary-Input
    $old.proxyProbe = $null
    $old.selectedProxyTransportScheme = $null
    $r = Get-ShareableDiagnostic $old
    Equal $r.probeScope $null
    Equal $r.transport $null
}

Scenario 'Carry zero or one diagnostic result as an array after JSON serialization' {
    foreach ($size in 0,1) {
        $old = Summary-Input
        $old.endpointResults = @($old.endpointResults | Select-Object -First $size)
        $r = Get-ShareableDiagnostic $old | ConvertTo-Json -Depth 6 | ConvertFrom-Json
        Check ($r.endpointResults -is [array])
        Equal $r.endpointResults.Count $size
    }
}

Scenario 'Return JSON automatically and suppress endpoint identity in shareable mode' {
    $raw = & $cmd -Shareable -Route Proxy -Proxy invalid -EndpointUrl 'https://private-fixture.test:9000/a?q=1'
    $r = $raw | ConvertFrom-Json
    Equal $r.version (Get-LauncherVersion -Root $root)
    Equal $r.routeVerdict 'no_route_attempted'
    Check ("$raw" -notmatch 'private-fixture|9000|www.googleapis.com')
}

Scenario 'Skip the process inventory entirely when sharing a diagnostic' {
    $calls = [Collections.Generic.List[int]]::new()
    function Get-CimInstance { $calls.Add(1) }
    $r = & $cmd -Shareable -AsJson -Route Proxy -Proxy invalid | ConvertFrom-Json
    Equal $calls.Count 0
    Equal $r.resultType 'diagnose_summary'
}

Scenario 'Keep the machine-readable full report available when sharing is not selected' {
    $r = & $cmd -Route Proxy -Proxy invalid -AsJson -SkipProcessCheck | ConvertFrom-Json
    Equal $r.resultType 'diagnose'
    Equal $r.endpointHost 'oauth2.googleapis.com'
    Equal $r.processState 'skipped'
}

Scenario 'Verify a real failed TLS request remains useful without disclosing the local endpoint' {
    $t = Start-LoopbackFixture -Scheme https
    try {
        $raw = & $cmd -Shareable -Route Direct -EndpointUrl $t.Candidate.Uri.AbsoluteUri
        $r = $raw | ConvertFrom-Json
        Equal $r.routeVerdict 'direct_only_failed'
        Equal $r.endpointResults[0].attempted $true
        Check ("$raw" -notmatch '127\.0\.0\.1|endpointPort|selectedProxy')
    } finally { Stop-LoopbackFixture $t }
}
