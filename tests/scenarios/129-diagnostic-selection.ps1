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
