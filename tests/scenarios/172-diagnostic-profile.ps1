# Use the same explicit proxy profile in connectivity diagnostics

$tool = Join-Path $root 'scripts\diagnose.ps1'
$profilePath = Join-Path $temp 'private-fixture.json'
function Profile-Probe([string]$Text,[hashtable]$Options=@{}) {
    [IO.File]::WriteAllText($profilePath,$Text)
    $raw = & $tool -ConfigPath $profilePath -EndpointUrl 'https://127.0.0.1:1/fixture' -SkipProcessCheck -AsJson @Options
    Check ($raw -notmatch 'private-fixture')
    $raw | ConvertFrom-Json
}

Scenario 'Use a proxy-only default for an explicit file even when proxy selection fails' {
    $r = Profile-Probe '{}' @{Proxy='invalid'}
    Equal $r.route 'proxy'
    Equal $r.configLoaded $true
    Equal $r.endpointResults[0].attempted $false
    Equal $r.endpointResults[1].attempted $false
}

Scenario 'Use configured probe settings without inheriting application argument contents' {
    $r = Profile-Probe '{"ProxyTimeoutMilliseconds":870,"ProxyProbeTarget":"EXAMPLE.TEST:8443","Arguments":"private-fixture"}' @{Proxy='invalid'}
    Equal $r.proxyTimeoutMilliseconds 870
    Equal $r.probeTarget 'example.test:8443'
}

Scenario 'Keep explicit diagnostic overrides ahead of profile values' {
    $r = Profile-Probe '{"ProxyTimeoutMilliseconds":800,"ProxyProbeTarget":"example.test:8443"}' @{Proxy='invalid';ProxyTimeoutMilliseconds=200;ProxyProbeTarget='localhost:123'}
    Equal $r.proxyTimeoutMilliseconds 200
    Equal $r.probeTarget 'localhost:123'
}

Scenario 'Use the endpoint authority instead of a file target when explicitly requested' {
    $r = Profile-Probe '{"ProxyProbeTarget":"example.test:8443"}' @{Proxy='invalid';UseEndpointAsProbe=$true}
    Equal $r.probeTarget '127.0.0.1:1'
}

Scenario 'Never contact even a direct route when a selected profile is malformed' {
    $r = Profile-Probe '{"private-fixture":true}' @{Route='Both'}
    Equal $r.resultType 'error'
    Equal $r.errorContext 'unknown_field'
    Check (-not $r.PSObject.Properties['endpointResults'])
}

Scenario 'Require explicitly selected files rather than falling back to automatic discovery' {
    $f = Join-Path $temp 'private-fixture-missing.json'
    $raw = & $tool -ConfigPath $f -Shareable -EndpointUrl 'https://127.0.0.1:1/'
    Check ($raw -notmatch 'private-fixture')
    Equal ($raw | ConvertFrom-Json).errorContext 'missing_configuration'
}

Scenario 'Reject a direct-only profile combination rather than ignoring the file' {
    $r = Profile-Probe '{}' @{Route='Direct'}
    Equal $r.errorCode 'mode_conflict'
    Equal $r.errorContext 'route'
}

Scenario 'Enforce owner policy before any diagnostic request is made' {
    $r = Profile-Probe '{"RequireOwnerPath":true,"AllowRemoteProxy":true,"Proxy":"127.0.0.1:8000"}'
    Equal $r.errorCode 'owner_policy_conflict'
    Equal $r.errorContext 'owner_policy'
}

Scenario 'Do not disclose the hostname of an unapproved profile proxy' {
    $r = Profile-Probe '{"Proxy":"private-fixture.invalid:8000"}' @{Shareable=$true}
    Equal $r.errorCode 'proxy_url_invalid'
    Equal $r.errorContext 'proxy_value'
}

Scenario 'Read the explicit proxy from a real profile and send the preflight to the loopback fixture' {
    $server = Start-LoopbackFixture
    try {
        $text = @{ Proxy=$server.Candidate.Uri.AbsoluteUri;AllowRemoteProxy=$true } | ConvertTo-Json -Compress
        $r = Profile-Probe $text @{RequestTimeoutSeconds=2}
        Equal $r.route 'proxy'
        Equal $r.endpointResults[0].attempted $false
        Equal $r.selectedProxyPort $server.Candidate.Uri.Port
        Check ($server.Requests.Count -ge 1)
    } finally { Stop-LoopbackFixture $server }
}
