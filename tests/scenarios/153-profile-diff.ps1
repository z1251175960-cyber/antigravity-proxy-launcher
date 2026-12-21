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

Scenario 'Separate actual transport changes from field presence' {
    $r = Diff-Profiles '{"Proxy":"socks5://127.0.0.1:1234"}' '{"Proxy":"socks5h://127.0.0.1:1234"}'
    Equal $r.changedFields @('Proxy')
    Equal $r.onlySuppliedInBase @()
    Equal $r.sameSettings $false
}

Scenario 'Keep argument boundaries when a separator occurs inside a token' {
    $r = Diff-Profiles '{"ArgumentList":["a,b","c"]}' '{"ArgumentList":["a","b,c"]}'
    Equal $r.changedFields @('ArgumentList')
}

Scenario 'Distinguish missing arguments, empty arrays and an array containing an empty string' {
    Equal (Diff-Profiles '{}' '{"ArgumentList":[]}').changedFields @('ArgumentList')
    Equal (Diff-Profiles '{"ArgumentList":[]}' '{"ArgumentList":[""]}').sameSettings $false
    Equal (Diff-Profiles '{"ArgumentList":[]}' '{"ArgumentList":[]}').sameSettings $true
}

Scenario 'Preserve spelling in raw arguments and avoid disclosing arbitrary user text' {
    $r = Diff-Profiles '{"Arguments":"private-fixture=X","AppPath":"C:\\private-fixture"}' '{"Arguments":"private-fixture=x"}'
    Equal $r.changedFields @('AppPath','Arguments')
    Equal $r.onlySuppliedInBase @('AppPath')
}

Scenario 'Compare normalized bypass lists rather than input punctuation' {
    $r = Diff-Profiles '{"AdditionalNoProxy":"b.test,a.test","ChromiumBypassList":"one,two"}' '{"AdditionalNoProxy":"a.test;b.test","ChromiumBypassList":"one;two;two"}'
    Equal $r.sameSettings $true
}

Scenario 'Report a malformed base before attempting to compare two invalid files' {
    $r = Diff-Profiles '{"private-fixture":true}' '{'
    Equal $r.errorSide 'base'
    Equal $r.errorContext 'unknown_field'
    Equal $r.sameSettings $null
    Equal $r.changedFields @()
}

Scenario 'Refuse a comparison that requires unapproved remote proxy use' {
    $r = Diff-Profiles '{}' '{"Proxy":"http://private-fixture.test:8888"}'
    Equal $r.valid $false
    Equal $r.errorSide 'comparison'
    Equal $r.errorContext 'proxy_value'
    Equal $r.errorCode 'proxy_url_invalid'
    Equal $r.sameSettings $null
}
