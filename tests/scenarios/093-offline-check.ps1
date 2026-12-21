# Inspect a profile without discovery, process queries or network traffic

$tool = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
$file = Join-Path $temp 'private-fixture.json'
function Inspect-Profile([string]$Text) {
    [IO.File]::WriteAllText($file,$Text)
    $raw = & $tool -ConfigPath $file -ConfigOnly -AsJson
    Check ("$raw" -notmatch 'private-fixture')
    $raw | ConvertFrom-Json
}

Scenario 'Add an offline configuration report distinct from runtime health' {
    $r = & $tool -NoConfig -ConfigOnly -AsJson | ConvertFrom-Json
    Equal $r.resultType 'configuration'
    Equal $r.source 'defaults'
    Equal $r.valid $true
    Equal $r.proxySelection 'auto'
    Check (-not $r.PSObject.Properties['healthy'])
}

Scenario 'Do not read registry settings or inspect processes in file-only mode' {
    function Get-ItemProperty { throw 'Registry access' }
    function Get-Process { throw 'Process access' }
    function Get-NetTCPConnection { throw 'Listener access' }
    $r = Inspect-Profile '{"AppPath":"private-fixture","Proxy":"Auto"}'
    Equal $r.source 'file'
    Equal $r.valid $true
}

Scenario 'Validate an unbound loopback endpoint without requiring a listening port' {
    $r = Inspect-Profile '{"Proxy":"socks5h://[::1]:1"}'
    Equal $r.proxySelection 'explicit'
    Equal $r.proxyTransportScheme 'socks5h'
    Equal $r.suppliedFields @('Proxy')
}

Scenario 'Enforce the file remote policy without doing a DNS lookup' {
    $r = Inspect-Profile '{"Proxy":"private-fixture.invalid:8080"}'
    Equal $r.valid $false
    Equal $r.errorContext 'proxy_value'
    Equal $r.errorCode 'proxy_url_invalid'
}

Scenario 'Check explicit remote permission without displaying the address or target' {
    $r = Inspect-Profile '{"Proxy":"https://private-fixture.invalid:443","AllowRemoteProxy":true,"ProxyProbeTarget":"private-fixture.test:443"}'
    Equal $r.valid $true
    Equal $r.proxyTransportScheme 'https'
}

Scenario 'Do not emit unrecognized property names or values on parser errors' {
    $r = Inspect-Profile '{"private-fixture":"private-fixture"}'
    Equal $r.valid $false
    Equal $r.errorContext 'unknown_field'
    Equal $r.suppliedFields @()
}

Scenario 'Reject conflicting profile selection switches rather than silently ignoring a path' {
    Reject { & $tool -ConfigOnly -ConfigPath $file -NoConfig } 'NoConfig.*ConfigPath'
    Reject { & $tool -ConfigOnly -Compact -AsJson } 'either'
}

Scenario 'Make runtime-only overrides explicit errors in file inspection mode' {
    Reject { & $tool -ConfigOnly -AllowRemoteProxy:$false } 'without -AllowRemoteProxy'
    Reject { & $tool -ConfigOnly -Proxy 'private-fixture' } 'without -Proxy'
    Reject { & $tool -ConfigOnly -IncludeDiscoveryReport } 'without -IncludeDiscoveryReport'
}

Scenario 'Offer single-line compact failure output for a missing explicit profile' {
    $line = & $tool -ConfigOnly -ConfigPath (Join-Path $temp 'absent.json') -Compact
    Equal $line 'valid=False; source=unavailable; code=configuration_invalid; context=missing_configuration'
}

Scenario 'Exercise the distributed example as an offline configuration check' {
    $r = & $tool -ConfigOnly -ConfigPath (Join-Path $root 'launcher.example.json') -AsJson | ConvertFrom-Json
    Equal $r.valid $true
    Equal $r.version (Get-LauncherVersion -Root $root)
    Equal $r.errorCode $null
}
