# Choose the CONNECT target and reuse launcher discovery policy in diagnostics

$cmd = Join-Path $root 'scripts\diagnose.ps1'
function Compare-Connect([hashtable]$Extra) {
    $f = Start-LoopbackFixture
    try {
        $argsMap = @{Route='Proxy';SkipProcessCheck=$true;Proxy=$f.Candidate.Uri.AbsoluteUri;AllowRemoteProxy=$true;AsJson=$true;EndpointUrl='https://example.test:9443/private-fixture?item=hidden';RequestTimeoutSeconds=3}
        $raw = & $cmd @argsMap @Extra
        Check ("$raw" -notmatch 'private-fixture|item=hidden')
        [pscustomobject]@{Json=($raw|ConvertFrom-Json);Wire=$f.Requests.ToArray()}
    } finally { Stop-LoopbackFixture $f }
}

Scenario 'Select the explicit HTTPS endpoint port without copying a request path' {
    Equal (Get-DiagnosticProbeTarget ([uri]'https://example.test:8888/private-fixture?secret=1')) 'example.test:8888'
}

Scenario 'Render implicit HTTPS ports and IPv6 authorities consistently' {
    Equal (Get-DiagnosticProbeTarget ([uri]'https://[::1]/test')) '[::1]:443'
    Equal (Get-DiagnosticProbeTarget ([uri]'https://EXAMPLE.TEST/')) 'example.test:443'
}

Scenario 'Reject conflicting probe target choices before a connection' {
    $r = Compare-Connect @{UseEndpointAsProbe=$true;ProxyProbeTarget='example.test:8000'}
    Equal $r.Wire @()
    Equal $r.Json.proxyDiscoveryErrorCode 'probe_target_invalid'
    Equal $r.Json.selectedProxy $null
}

Scenario 'Reject malformed custom probe targets without printing the supplied value' {
    $r = Compare-Connect @{ProxyProbeTarget='private-fixture/path'}
    Equal $r.Json.probeTarget $null
    Equal $r.Json.proxyAttempted $false
    Equal $r.Wire.Count 0
}

Scenario 'Apply CLI discovery bounds at the diagnostic entry point too' {
    foreach ($extra in @(@{DiscoveryMaxCandidates=0},@{DiscoveryBudgetMilliseconds=1},@{DiscoverySource='none'})) {
        Reject { & $cmd -Route Proxy -Proxy invalid @extra } 'Discovery'
    }
}

Scenario 'Do not allow protocol-only mode to silently override owner path requirements' {
    $r = Compare-Connect @{RequireOwnerPath=$true}
    Equal $r.Json.proxyDiscoveryErrorCode 'owner_policy_conflict'
    Equal $r.Wire.Count 0
}

Scenario 'Keep the default handshake independent of a custom endpoint' {
    $r = Compare-Connect @{}
    Equal $r.Json.probeTarget 'www.googleapis.com:443'
    Check ($r.Wire[0].StartsWith('CONNECT www.googleapis.com:443 '))
    Equal $r.Json.proxyProbe.scope 'http_connect'
}

Scenario 'Verify the endpoint opt-in on the actual first and second CONNECT messages' {
    $r = Compare-Connect @{UseEndpointAsProbe=$true}
    Equal $r.Wire.Count 2
    foreach ($line in $r.Wire) { Check ($line.StartsWith('CONNECT example.test:9443 ') -and $line -notmatch 'private-fixture') }
    Equal $r.Json.probeTarget 'example.test:9443'
}

Scenario 'Preserve independently chosen preflight and request destinations' {
    $r = Compare-Connect @{ProxyProbeTarget='CHECK.test:8443';DiscoverySource='Windows'}
    Check ($r.Wire[0].StartsWith('CONNECT check.test:8443 '))
    Check ($r.Wire[1].StartsWith('CONNECT example.test:9443 '))
    Equal $r.Json.selectionAttempts 0
}

Scenario 'Avoid proxy probe metadata entirely in direct-only mode' {
    $f = Start-LoopbackFixture -Scheme https
    try {
        $r = & $cmd -Route Direct -SkipProcessCheck -EndpointUrl $f.Candidate.Uri.AbsoluteUri -AsJson | ConvertFrom-Json
        Equal $r.probeTarget $null
        Equal $r.proxyProbe $null
        Equal $r.selectionAttempts 0
    } finally { Stop-LoopbackFixture $f }
}
