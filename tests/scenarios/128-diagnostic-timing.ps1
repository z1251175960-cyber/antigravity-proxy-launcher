# Retain other route results when the diagnostic client fails

$target = [uri]'https://example.invalid/'
function Unavailable-Route([string]$ProxyUrl='') {
    function Invoke-DiagnosticEndpoint { throw 'private-fixture' }
    Measure-DiagnosticRoute -Endpoint $target -ProxyUrl $ProxyUrl
}

Scenario 'Isolate an unavailable HTTP client from endpoint reachability verdicts' {
    $r = Unavailable-Route
    Equal $r.state 'unavailable'
    Equal $r.attempted $false
    Equal $r.code 'client_error'
    Equal $r.ok $false
}

Scenario 'Report a measured duration even when the client produced no status' {
    $r = Unavailable-Route
    Check ($r.elapsedMilliseconds -is [int] -and $r.elapsedMilliseconds -ge 0)
    Equal $r.httpStatus ''
    Equal $r.curlExitCode $null
}

Scenario 'Keep client exceptions and credentials out of exported route JSON' {
    $r = Unavailable-Route 'http://localhost:8080'
    Equal $r.label 'proxy'
    Check (($r | ConvertTo-Json) -notmatch 'private-fixture|localhost')
}

Scenario 'Keep skipped rows untimed rather than reporting instantaneous transfers' {
    Equal (New-SkippedDiagnosticRoute direct not_requested).elapsedMilliseconds $null
    Equal (New-SkippedDiagnosticRoute proxy proxy_unavailable).elapsedMilliseconds $null
}

Scenario 'Distinguish a timed-out transfer from an unavailable client' {
    function Invoke-DiagnosticEndpoint { New-DiagnosticEndpointResult direct '' $null }
    $r = Measure-DiagnosticRoute $target
    Equal $r.attempted $true
    Equal $r.code 'client_timeout'
    Equal $r.state 'failed'
}

Scenario 'Avoid labeling two unavailable clients as two failed network connections' {
    $a = Unavailable-Route
    $b = Unavailable-Route 'localhost:8080'
    Equal (Get-DiagnosticVerdict $a $b) 'no_route_attempted'
}

Scenario 'Preserve an HTTP response despite an unavailable second route' {
    function Invoke-DiagnosticEndpoint { New-DiagnosticEndpointResult direct '503' 0 }
    $a = Measure-DiagnosticRoute $target
    $b = Unavailable-Route 'localhost:8080'
    Equal $a.httpStatus '503'
    Equal (Get-DiagnosticVerdict $a $b) 'direct_only_reachable'
}

Scenario 'Do not hide a successful proxy route if the direct client was unavailable' {
    $a = Unavailable-Route
    $b = New-DiagnosticEndpointResult proxy '204' 0
    Equal (Get-DiagnosticVerdict $a $b) 'proxy_only_reachable'
}

Scenario 'Pass request timeout and method unchanged through the measurement layer' {
    function Invoke-DiagnosticEndpoint($Method,$TimeoutSeconds,$ProxyUrl) {
        if ($Method -eq 'Head' -and $TimeoutSeconds -eq 5 -and $ProxyUrl) { New-DiagnosticEndpointResult proxy '200' 0 }
        else { throw 'parameters' }
    }
    $r = Measure-DiagnosticRoute $target -Method Head -ProxyUrl 'localhost:8080' -TimeoutSeconds 5
    Equal $r.ok $true
    Equal $r.label 'proxy'
}

Scenario 'Include elapsed milliseconds in a real loopback route failure' {
    $f = Start-LoopbackFixture -Scheme https
    try {
        $cmd = Join-Path $root 'scripts\diagnose.ps1'
        $r = & $cmd -Route Direct -EndpointUrl $f.Candidate.Uri.AbsoluteUri -SkipProcessCheck -AsJson | ConvertFrom-Json
        Equal $r.endpointResults[0].state 'failed'
        Check ($r.endpointResults[0].elapsedMilliseconds -ge 0)
        Equal $r.endpointResults[1].elapsedMilliseconds $null
    } finally { Stop-LoopbackFixture $f }
}
