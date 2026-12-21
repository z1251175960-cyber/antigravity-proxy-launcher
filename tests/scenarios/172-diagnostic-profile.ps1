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
