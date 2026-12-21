# Support per-launch NO_PROXY additions and explicit clearing

$probe = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
$launch = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$profileFile = Join-Path $temp 'rules.json'
[IO.File]::WriteAllText($profileFile,'{"AdditionalNoProxy":"file.test,office.test"}')
function Read-Rules([hashtable]$Overrides) {
    $raw = & $probe -ConfigPath $profileFile -SkipAppCheck -Proxy 'invalid.invalid' -AsJson @Overrides
    Check ("$raw" -notmatch 'private-fixture|file\.test|office\.test')
    $raw | ConvertFrom-Json
}

Scenario 'Use the file rules when neither command line supplies a replacement' {
    $r = Read-Rules @{}
    Equal $r.noProxySummary.additionalCount 2
    Equal $r.configLoaded $true
}

Scenario 'Apply a one-shot list instead of appending to the profile list' {
    $r = Read-Rules @{AdditionalNoProxy='private-fixture.test;Private-Fixture.test'}
    Equal $r.noProxySummary.additionalCount 1
    Equal $r.noProxySummary.hasLocalhost $true
}

Scenario 'Allow an empty CLI value to clear only the profile contribution' {
    $r = Read-Rules @{AdditionalNoProxy=''}
    Equal $r.noProxySummary.additionalCount 0
    Check ($r.noProxyTokenCount -ge 3)
}

Scenario 'Ignore a profile entirely on request while accepting a per-launch addition' {
    $r = Read-Rules @{NoConfig=$true;AdditionalNoProxy='a.test'}
    Equal $r.noProxySummary.additionalCount 1
    Equal $r.configLoaded $false
}

Scenario 'Exclude transient routing switches from an offline file assessment' {
    Reject { & $probe -ConfigOnly -AdditionalNoProxy 'private-fixture' } 'without -AdditionalNoProxy'
}

Scenario 'Keep an invalid bypass from starting discovery or exposing its text' {
    $r = Read-Rules @{AdditionalNoProxy='private-fixture@localhost';IncludeDiscoveryReport=$true}
    Equal $r.proxyErrorCode 'configuration_invalid'
    Equal $r.discoveryReport $null
    Equal $r.noProxySummary.additionalCount 0
    Equal $r.healthy $false
}

Scenario 'Reject invalid launcher additions before even checking an explicit executable' {
    $r = & $launch -NoConfig -AppPath 'X:\missing.exe' -AdditionalNoProxy 'bad value' -ValidateOnly -AsJson | ConvertFrom-Json
    Equal $r.errorCode 'configuration_invalid'
    Check ($r.message -match 'AdditionalNoProxy')
}

Scenario 'Show an effective count in validate-only mode against an actual loopback proxy' {
    $server = Start-LoopbackFixture
    try {
        $raw = & $launch -ConfigPath $profileFile -Proxy $server.Candidate.Uri.AbsoluteUri -AllowRemoteProxy -AdditionalNoProxy 'private-fixture.test' -ValidateOnly -AsJson
        $r = $raw | ConvertFrom-Json
        Equal $r.additionalNoProxyCount 1
        Equal $r.proxyValidation.Ok $true
        Equal $server.Requests.Count 1
        Check ("$raw" -notmatch 'private-fixture')
    } finally { Stop-LoopbackFixture $server }
}

Scenario 'Do not reinterpret a bad file as valid when the CLI hides its problematic setting' {
    [IO.File]::WriteAllText($profileFile,'{"AdditionalNoProxy":"private-fixture value"}')
    try {
        $r = Read-Rules @{AdditionalNoProxy='valid.test'}
        Equal $r.configLoaded $false
        Equal $r.configErrorContext 'additional_no_proxy'
        Equal $r.proxyError $null
    } finally { [IO.File]::WriteAllText($profileFile,'{"AdditionalNoProxy":"file.test,office.test"}') }
}

Scenario 'Prove that transient changes do not rewrite the underlying JSON profile' {
    $before = [IO.File]::ReadAllText($profileFile)
    $null = Read-Rules @{AdditionalNoProxy='transient.test'}
    Equal ([IO.File]::ReadAllText($profileFile)) $before
    Equal (Read-Rules @{}).noProxySummary.additionalCount 2
}
