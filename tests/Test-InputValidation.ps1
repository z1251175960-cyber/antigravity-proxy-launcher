[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'scripts\ProxyLauncher.Common.ps1')
. (Join-Path $PSScriptRoot 'TestSupport.ps1')
. (Join-Path $PSScriptRoot 'LoopbackFixture.ps1')
$start = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$status = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'

foreach ($value in @('localhost:80','http://127.0.0.1:80/','https://localhost:443',
    '[::1]:7890','socks5://[::1]:1080/','socks5h://127.0.0.1:1080')) {
    $uri = ConvertTo-ProxyUri $value
    Assert ($uri.IsAbsoluteUri -and $uri.Port -gt 0) 'supported explicit endpoint forms'
}
foreach ($value in @('http://127.0.0.1','http://@127.0.0.1:3128','http://127.0.0.1:3128/a/..',
    'http://127.0.0.1:3128/?','http://127.0.0.1:3128/#','http://127.0.0.1:3128\',
    'http://127.0.0.1:0','http://localhost:65536','http://dummy:private-marker@127.0.0.1:999999',
    'http://127.0.0.1:3128?private-marker','private-marker://localhost:80',"localhost:80`r`n")) {
    $message = $null
    try { $null = ConvertTo-ProxyUri -Proxy $value -AllowRemote } catch { $message = $_.Exception.Message }
    Assert ((Get-LauncherErrorCode $message) -eq 'proxy_url_invalid' -and $message -notmatch 'private-marker') 'malformed proxy must fail without echoing candidate'
}
$private = 'http://dummy:private-marker@127.0.0.1:999999'
$verboseLines = @(New-ProxyCandidate -Value $private -Source 'fixture' -Verbose 4>&1)
Assert ($verboseLines.Count -eq 1 -and "$verboseLines" -notmatch 'private-marker') 'verbose discovery must redact invalid endpoints'
$launchLines = & $start -NoConfig -Proxy $private -ValidateOnly -AsJson
Assert (($launchLines | ConvertFrom-Json).errorCode -eq 'proxy_url_invalid' -and "$launchLines" -notmatch 'private-marker') 'launcher JSON must redact malformed endpoints'
foreach ($target in @('[127.0.0.1]:443','..:443','[::1%2]:443','test..invalid:443',"target.test:443`n")) {
    $message = $null
    try { $null = ConvertTo-ProxyProbeTarget $target } catch { $message = $_.Exception.Message }
    Assert ((Get-LauncherErrorCode $message) -eq 'probe_target_invalid') 'invalid raw probe target'
}
$badBypass = & $status -NoConfig -SkipAppCheck -ChromiumBypassList 'private-marker;"' -AsJson
Assert (($badBypass | ConvertFrom-Json).proxyErrorCode -eq 'bypass_list_invalid' -and "$badBypass" -notmatch 'private-marker') 'invalid bypass list is a structured, redacted failure'
$emptyProxy = & $status -NoConfig -SkipAppCheck -Proxy '' -AsJson | ConvertFrom-Json
Assert ($emptyProxy.proxyErrorCode -eq 'proxy_url_invalid' -and -not $emptyProxy.healthy) 'explicit empty proxy must not trigger Auto'
$badTarget = & $status -NoConfig -SkipAppCheck -ProxyProbeTarget 'https://example.test/private-marker' -AsJson
$row = $badTarget | ConvertFrom-Json
Assert (-not $row.healthy -and $row.proxyErrorCode -eq 'probe_target_invalid' -and "$badTarget" -notmatch 'private-marker') 'rejected target must not be echoed'
Assert ($row.healthCriteria -is [array] -and $row.healthCriteria.Length -eq 1 -and $row.proxySources -is [array] -and $row.proxySources.Length -eq 0) 'empty and singleton JSON arrays must not collapse'
Assert ((Get-LauncherErrorCode 'Configuration field ProxyTimeoutMilliseconds must be an integer.') -eq 'configuration_invalid') 'bad timeout type is not a network timeout'

$temp = New-LauncherTestDirectory
$server = $null
try {
    $server = Start-LoopbackFixture
    $options = @{ Proxy = $server.Candidate.Uri.AbsoluteUri; AllowRemoteProxy = $true; AsJson = $true }
    $config = Join-Path $temp 'launcher.json'
    $missing = & $status -ConfigPath $config -IncludeDiscoveryReport -SkipAppCheck @options | ConvertFrom-Json
    Assert ($missing.configErrorContext -eq 'missing_configuration' -and -not $missing.healthy -and $null -eq $missing.discoveryReport) 'explicit missing config must fail closed'
    $missingLaunch = & $start -ConfigPath $config -ValidateOnly @options | ConvertFrom-Json
    Assert ($missingLaunch.errorCode -eq 'configuration_invalid') 'missing config launch must be rejected'
    foreach ($bad in @('','null','false','[{"Proxy":"Auto"}]','{"Proxy":"http://dummy:private-marker@127.0.0.1:3128"}',
        '{"Arguments":"private-marker"', '{"private-marker":1}', '{"Arguments":"private-marker\u0000"}', '{"ProxyTimeoutMilliseconds":"private-marker"}')) {
        [IO.File]::WriteAllText($config, $bad)
        $metadata = Get-LauncherConfigMetadata -Path $config
        Assert (-not $metadata.loaded -and $metadata.errorCode -and $metadata.error -notmatch 'private-marker') 'invalid configuration metadata must not disclose input'
        $lines = & $status -SkipAppCheck -ConfigPath $config @options
        $row = $lines | ConvertFrom-Json
        Assert (-not $row.healthy -and -not $row.configLoaded -and -not $row.healthChecks.configuration -and $row.healthCriteria -contains 'configuration') 'invalid config must prevent healthy status'
        Assert ("$lines" -notmatch 'private-marker') 'invalid config JSON and keys must not be echoed'
    }
    Assert ($server.Requests.Count -eq 0) 'invalid config must not fall through to a proxy probe'
    $ignored = & $status -NoConfig -ConfigPath $config -SkipAppCheck @options | ConvertFrom-Json
    Assert ($ignored.healthy -and -not $ignored.configLoaded -and $null -eq $ignored.configError) 'NoConfig must explicitly bypass invalid file'
    Assert ($ignored.proxySources -is [array] -and $ignored.proxySources.Length -eq 1) 'singleton sources stay arrays'
} finally {
    if ($server) { Stop-LoopbackFixture $server }
    Remove-LauncherTestDirectory $temp
}
Write-Host 'Input validation, redaction and configuration checks passed.'
