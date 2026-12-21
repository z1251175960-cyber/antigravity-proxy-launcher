# Compare resolved configuration settings without returning their values

function Diff-Profiles([string]$Base,[string]$Other) {
    $first = Join-Path $temp 'private-fixture-base.json'
    $second = Join-Path $temp 'private-fixture-other.json'
    [IO.File]::WriteAllText($first,$Base)
    [IO.File]::WriteAllText($second,$Other)
    $result = Compare-LauncherConfigProfiles -Path $first -Required -ComparePath $second
    Check (($result | ConvertTo-Json -Depth 5) -notmatch 'private-fixture')
    $result
}

Scenario 'Report explicit defaults without claiming the settings changed' {
    $r = Diff-Profiles '{}' '{"Proxy":"auto","SchemaVersion":1,"StartupTimeoutSeconds":20}'
    Equal $r.valid $true
    Equal $r.sameSettings $true
    Equal $r.changedFields @()
    Equal $r.onlySuppliedInComparison @('SchemaVersion','Proxy','StartupTimeoutSeconds')
}

Scenario 'Compare by canonical names independently of JSON casing and property order' {
    $r = Diff-Profiles '{"Proxy":"Auto","skipwindowcheck":true}' '{"SKIPWINDOWCHECK":true,"proxy":"AUTO"}'
    Equal $r.sameSettings $true
    Equal $r.onlySuppliedInBase @()
    Equal $r.onlySuppliedInComparison @()
}

Scenario 'Normalize equivalent IPv6 endpoint spellings and DNS target case' {
    $r = Diff-Profiles '{"Proxy":"http://[::1]:80","ProxyProbeTarget":"EXAMPLE.TEST:0443"}' '{"Proxy":"http://[0:0:0:0:0:0:0:1]:80","ProxyProbeTarget":"example.test:443"}'
    Equal $r.sameSettings $true
}
