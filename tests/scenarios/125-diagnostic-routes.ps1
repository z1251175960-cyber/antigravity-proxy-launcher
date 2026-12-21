# Let users test only a direct or only a proxied endpoint route

$cmd = Join-Path $root 'scripts\diagnose.ps1'
function Get-CimInstance { @() }
function Measure-Routes([string]$Mode,[switch]$Bad,[switch]$Default) {
    $f = Start-LoopbackFixture
    $t = $null
    try {
        $t = Start-LoopbackFixture -Scheme https
        $o = @{EndpointUrl=($t.Candidate.Uri.AbsoluteUri+'private-fixture');Proxy=$f.Candidate.Uri.AbsoluteUri;AllowRemoteProxy=$true;AsJson=$true;RequestTimeoutSeconds=3}
        if (-not $Default) { $o.Route = $Mode }
        if ($Bad) { $o.Proxy = 'not-valid' }
        $raw = & $cmd @o
        Check ("$raw" -notmatch 'private-fixture')
        [pscustomobject]@{Data=($raw | ConvertFrom-Json);Direct=$t.Requests.Count;Proxy=$f.Requests.Count}
    } finally {
        if ($t) { Stop-LoopbackFixture $t }
        Stop-LoopbackFixture $f
    }
}

Scenario 'Add an explicit no-direct diagnostic route even when proxy selection fails' {
    $r = & $cmd -Route Proxy -Proxy invalid -EndpointUrl 'https://127.0.0.1:1/' -AsJson | ConvertFrom-Json
    Equal $r.routeVerdict 'no_route_attempted'
    Equal $r.proxyAttempted $false
    Equal $r.directAttempted $false
    Equal @($r.endpointResults.code) @('not_requested','proxy_unavailable')
}

Scenario 'Reject an unsupported diagnostic route before selection' {
    Reject { & $cmd -Route Neither -Proxy invalid -EndpointUrl 'https://127.0.0.1:1/' } 'Route'
    Reject { & $cmd -Route '' -Proxy invalid -EndpointUrl 'https://127.0.0.1:1/' } 'Route'
}

Scenario 'Do not lose proxy selection errors in a skipped route result' {
    $r = & $cmd -Route Proxy -Proxy 'bad' -EndpointUrl 'https://localhost:1/' -AsJson | ConvertFrom-Json
    Equal $r.proxyDiscoveryErrorCode 'proxy_url_invalid'
    Equal $r.selectedProxy $null
    Equal $r.endpointResults[1].state 'skipped'
}

Scenario 'Keep plain-text output explicit when neither endpoint request could run' {
    $messages = @(& $cmd -Route Proxy -Proxy 'bad' -EndpointUrl 'https://localhost:1/' 6>&1 3>&1)
    Check (("$messages" -match 'not requested') -and ("$messages" -match 'No endpoint requests were attempted'))
    Check ("$messages" -notmatch 'FAIL HTTP')
}

Scenario 'Use a canonical route label regardless of argument casing' {
    $r = & $cmd -Route pRoXy -Proxy invalid -EndpointUrl 'https://127.0.0.1:1/' -AsJson | ConvertFrom-Json
    Equal $r.route 'proxy'
    Equal @($r.endpointResults.label) @('direct','proxy')
}

Scenario 'Prove the direct-only path makes no handshake or proxy request' {
    $s = Measure-Routes Direct
    Equal $s.Direct 1
    Equal $s.Proxy 0
    Equal $s.Data.selectedProxy $null
    Equal $s.Data.proxyDiscoveryError $null
    Equal $s.Data.endpointResults[1].code 'not_requested'
}

Scenario 'Prove a proxy-only exchange never contacts the endpoint directly' {
    $s = Measure-Routes Proxy
    Equal $s.Direct 0
    Equal $s.Proxy 2
    Equal $s.Data.directAttempted $false
    Equal $s.Data.proxyAttempted $true
    Equal $s.Data.routeVerdict 'proxy_only_failed'
}

Scenario 'Confirm zero endpoint traffic after a failed proxy-only selection' {
    $s = Measure-Routes Proxy -Bad
    Equal $s.Direct 0
    Equal $s.Proxy 0
    Equal $s.Data.routeVerdict 'no_route_attempted'
}

Scenario 'Preserve a skipped verdict in default comparison mode without an available proxy' {
    $s = Measure-Routes Both -Bad
    Equal $s.Direct 1
    Equal $s.Proxy 0
    Equal $s.Data.routeVerdict 'direct_only_failed'
    Equal $s.Data.verdict 'direct_failed_proxy_skipped'
}

Scenario 'Keep the two-route default and one validation handshake per invocation' {
    $s = Measure-Routes '' -Default
    Equal $s.Direct 1
    Equal $s.Proxy 2
    Equal $s.Data.route 'both'
    Equal $s.Data.routeVerdict 'both_failed'
}
