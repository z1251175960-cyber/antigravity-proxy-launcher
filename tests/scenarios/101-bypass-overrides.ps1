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
