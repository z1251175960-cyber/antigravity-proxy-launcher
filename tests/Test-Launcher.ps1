[CmdletBinding()]
param([switch]$Live, [switch]$ReportScenarios)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$testEngine = (Get-Process -Id $PID).Path
$common = Join-Path $root 'scripts\ProxyLauncher.Common.ps1'
. $common

. (Join-Path $PSScriptRoot 'TestSupport.ps1')

Write-Host '[1/6] PowerShell parse checks'
$version = Get-LauncherVersion
Assert ($version -eq (Get-Content (Join-Path $root 'VERSION') -Raw).Trim()) 'bounded semantic version helper'
$scriptRoots = @((Join-Path $root 'scripts'), $PSScriptRoot)
foreach ($file in Get-ChildItem -LiteralPath $scriptRoots -Filter '*.ps1' -File) {
    $tokens = $null
    $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors) | Out-Null
    Assert ($errors.Count -eq 0) "$($file.Name): $(($errors | ForEach-Object Message) -join '; ')"
}

Write-Host '[2/6] Antigravity path validation'
$exampleConfig = Get-Content -LiteralPath (Join-Path $root 'launcher.example.json') -Raw | ConvertFrom-Json
Assert ($exampleConfig.SchemaVersion -eq 1 -and $exampleConfig.ProxyTimeoutMilliseconds -eq 1500 -and $exampleConfig.ChromiumBypassList) 'example configuration schema'
$fixtureDir = New-LauncherTestDirectory
try {
    $fixtureApp = Join-Path $fixtureDir 'Antigravity.exe'
    Set-Content -LiteralPath $fixtureApp -Value 'fixture' -Encoding ASCII
    $foundApp = Find-AntigravityPath -ExplicitPath $fixtureApp
    Assert ($foundApp -eq $fixtureApp) 'app path resolution'
    $pathRejected = $false
    try { Find-AntigravityPath -ExplicitPath 'relative\Antigravity.exe' | Out-Null } catch { $pathRejected = $true }
    Assert $pathRejected 'relative app path must be rejected'
    $tempConfig = Join-Path $fixtureDir 'launcher.json'
    Set-Content -LiteralPath $tempConfig -Value '{"SchemaVersion":1,"Proxy":"http://127.0.0.1:7890","StartupTimeoutSeconds":30,"ProxyTimeoutMilliseconds":2500,"ProxyProbeTarget":"example.test:8443","ChromiumBypassList":"localhost;example.test"}' -Encoding UTF8
    $loaded = Read-LauncherConfig -Path $tempConfig
    Assert ($loaded.Proxy -eq 'http://127.0.0.1:7890' -and $loaded.StartupTimeoutSeconds -eq 30 -and $loaded.ProxyTimeoutMilliseconds -eq 2500) 'configuration loading'
    $metadata = Get-LauncherConfigMetadata -Path $tempConfig
    Assert ($metadata.exists -and $metadata.loaded -and $metadata.bytes -gt 0 -and $metadata.schemaVersion -eq 1 -and $metadata.lastWriteTimeUtc -and $metadata.proxySelection -eq 'explicit' -and $metadata.proxyEndpoint -eq 'http://127.0.0.1:7890' -and $metadata.proxyIdentity -eq 'http://127.0.0.1:7890' -and $metadata.proxyTransportScheme -eq 'http' -and $metadata.useChromiumProxy) 'configuration metadata'
    Set-Content -LiteralPath $tempConfig -Value '{"Proxy":"Auto"}' -Encoding UTF8
    $legacyConfig = Read-LauncherConfig -Path $tempConfig
    Assert ($legacyConfig.SchemaVersion -eq 1 -and $legacyConfig.ProxyTimeoutMilliseconds -eq 1500 -and $legacyConfig.ChromiumBypassList -eq 'localhost;127.0.0.1;::1') 'legacy configuration defaults'
    Set-Content -LiteralPath $tempConfig -Value '{"UseChromiumProxy":false,"unknown":true}' -Encoding UTF8
    $configRejected = $false
    try { Read-LauncherConfig -Path $tempConfig | Out-Null } catch { $configRejected = $true }
    Assert $configRejected 'unknown configuration field must be rejected'
    Set-Content -LiteralPath $tempConfig -Value '{"SchemaVersion":1,"Proxy":"http://127.0.0.1:7890","UseChromiumProxy":false,"ProxyTimeoutMilliseconds":2500,"ProxyProbeTarget":"example.test:8443","ChromiumBypassList":"localhost;example.test"}' -Encoding UTF8
    $statusScript = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
    $configuredStatus = & $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -Proxy 'http://127.0.0.1:1' -ConfigPath $tempConfig -SkipAppCheck -AsJson | ConvertFrom-Json
    Assert ($configuredStatus.configLoaded -and $configuredStatus.configPathResolved -eq (Resolve-Path -LiteralPath $tempConfig).Path -and $configuredStatus.configSchemaVersion -eq 1 -and $configuredStatus.useChromiumProxy -eq $false -and $configuredStatus.proxyTimeoutMilliseconds -eq 2500 -and $configuredStatus.proxyProbeTarget -eq 'example.test:8443' -and $configuredStatus.chromiumBypassList -eq 'localhost;example.test') 'status should load and report launcher configuration'
    Assert ($configuredStatus.proxyProbeTargetNormalized -eq 'example.test:8443' -and $configuredStatus.proxyProbeTargetInput -eq 'example.test:8443') 'status should retain normalized probe target metadata'
    Set-Content -LiteralPath $tempConfig -Value '{"SchemaVersion":2}' -Encoding UTF8
    $schemaRejected = $false
    try { Read-LauncherConfig -Path $tempConfig | Out-Null } catch { $schemaRejected = $true }
    Assert $schemaRejected 'unsupported configuration schema must be rejected'
    Set-Content -LiteralPath $tempConfig -Value '{"SchemaVersion":1,"ProxyProbeTarget":"https://example.test:443/path"}' -Encoding UTF8
    $probeConfigRejected = $false
    try { Read-LauncherConfig -Path $tempConfig | Out-Null } catch { $probeConfigRejected = $true }
    Assert $probeConfigRejected 'invalid proxy probe target configuration must be rejected'
    $probeInvalidMetadata = Get-LauncherConfigMetadata -Path $tempConfig
    Assert (-not $probeInvalidMetadata.loaded -and $probeInvalidMetadata.errorCode -eq 'probe_target_invalid') 'probe target metadata error code'
    Set-Content -LiteralPath $tempConfig -Value '{"unknown":true}' -Encoding UTF8
    $invalidMetadata = Get-LauncherConfigMetadata -Path $tempConfig
    Assert (-not $invalidMetadata.loaded -and $invalidMetadata.errorCode -eq 'configuration_invalid' -and $invalidMetadata.errorContext -eq 'unknown_field') 'configuration metadata should expose a stable error context'
    $invalidStatus = & $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -Proxy 'http://127.0.0.1:1' -ConfigPath $tempConfig -AsJson | ConvertFrom-Json
    Assert ($invalidStatus.configErrorCode -eq 'configuration_invalid' -and $invalidStatus.configErrorContext -eq 'unknown_field') 'status should expose a stable configuration error context'
} finally {
    Remove-LauncherTestDirectory $fixtureDir
}
$fixtureDir = New-LauncherTestDirectory
try {
    $boundedFile = Join-Path $fixtureDir 'bounded.txt'
    Set-Content -LiteralPath $boundedFile -Value ('x' * 2048) -Encoding ASCII
    $boundedRejected = $false
    try { Read-BoundedTextFile -Path $boundedFile -MaxBytes 1024 -RetryCount 5 | Out-Null } catch { $boundedRejected = $true }
    Assert $boundedRejected 'oversized text input must be rejected'
    Set-Content -LiteralPath $boundedFile -Value 'retry-safe' -Encoding UTF8
    Assert ((Read-BoundedTextFile -Path $boundedFile -RetryCount 1 -RetryDelayMilliseconds 1).Trim() -eq 'retry-safe') 'bounded text retry read'
} finally {
    Remove-LauncherTestDirectory $fixtureDir
}

Write-Host '[3/6] Proxy URL validation'
& (Join-Path $PSScriptRoot 'Test-InputValidation.ps1')
$local = ConvertTo-ProxyUri -Proxy 'http://127.0.0.1:7890'
Assert ($local.Host -eq '127.0.0.1' -and $local.Port -eq 7890) 'local proxy URL parsing'
$ipv6 = ConvertTo-ProxyUri -Proxy 'http://[::1]:7890'
Assert (Test-IsLocalProxyHost -HostName $ipv6.Host) 'IPv6 loopback proxy URL parsing'
Assert ((ConvertTo-ProxyEndpointDisplay -Uri $ipv6) -eq 'http://[::1]:7890') 'safe IPv6 proxy endpoint display'
Assert (Test-IsLocalProxyHost -HostName 'LOCALHOST') 'localhost matching should be case-insensitive'
$socks = ConvertTo-ProxyUri -Proxy 'socks5://127.0.0.1:7891'
Assert ($socks.Scheme -eq 'socks5' -and $socks.Port -eq 7891) 'SOCKS5 proxy URL parsing'
$startInfo = New-AntigravityStartInfo -AppPath 'C:\Example App\Antigravity.exe' -ProxyUrl 'http://127.0.0.1:7890' -Arguments '--sample-flag' -UseChromiumProxy
Assert ($startInfo.Arguments -match '--proxy-server=http://127\.0\.0\.1:7890') 'Chromium proxy flag missing'
Assert ($startInfo.Arguments -match '--proxy-bypass-list=localhost;127\.0\.0\.1;::1') 'Chromium loopback bypass missing'
$customStartInfo = New-AntigravityStartInfo -AppPath 'C:\Example App\Antigravity.exe' -ProxyUrl 'http://127.0.0.1:7890' -ChromiumBypassList 'localhost;example.test' -UseChromiumProxy
Assert ($customStartInfo.Arguments -match '--proxy-bypass-list=localhost;example\.test') 'custom Chromium bypass list missing'
$normalizedBypass = ConvertTo-ChromiumBypassList -Value 'localhost, example.test;LOCALHOST'
Assert ($normalizedBypass -eq 'localhost;example.test') 'Chromium bypass normalization'
$bypassRejected = $false
try { ConvertTo-ChromiumBypassList -Value 'localhost;"bad' | Out-Null } catch { $bypassRejected = $true }
Assert $bypassRejected 'Chromium bypass must reject quotes'
$quoted = Join-WindowsCommandLineArguments -ArgumentList @('--user-data-dir', 'C:\Program Files\Antigravity', 'a"b')
Assert ($quoted -eq '--user-data-dir "C:\Program Files\Antigravity" "a\"b"') 'Windows argument quoting'
$emptyQuoted = ConvertTo-WindowsCommandLineArgument -Value ''
Assert ($emptyQuoted -eq '""') 'empty Windows argument quoting'
$trailingSlashQuoted = ConvertTo-WindowsCommandLineArgument -Value 'C:\Program Files\Antigravity\'
Assert ($trailingSlashQuoted -eq '"C:\Program Files\Antigravity\\"') 'trailing backslash quoting'
$embeddedQuoteQuoted = ConvertTo-WindowsCommandLineArgument -Value 'a b\c"d'
Assert ($embeddedQuoteQuoted -eq '"a b\c\"d"') 'embedded quote and backslash quoting'
$jsonArgs = ConvertFrom-LauncherArgumentsJson -Json '["--user-data-dir","C:\\Program Files\\Antigravity","plain"]'
Assert ($jsonArgs.Count -eq 3 -and $jsonArgs[1] -eq 'C:\Program Files\Antigravity') 'JSON argument list parsing'
$jsonRejected = $false
try { ConvertFrom-LauncherArgumentsJson -Json '["--ok",3]' | Out-Null } catch { $jsonRejected = $true }
Assert $jsonRejected 'JSON argument list must reject non-string values'
$emptyJsonArgs = @(ConvertFrom-LauncherArgumentsJson -Json '[]')
Assert ($emptyJsonArgs.Count -eq 0) 'empty JSON argument list'
$escapedJsonArgs = @(ConvertFrom-LauncherArgumentsJson -Json '["a\\b","quote\"value"]')
Assert ($escapedJsonArgs.Count -eq 2 -and $escapedJsonArgs[0] -eq 'a\b' -and $escapedJsonArgs[1] -eq 'quote"value') 'escaped JSON argument list'
$objectJsonRejected = $false
try { ConvertFrom-LauncherArgumentsJson -Json '{"x":1}' | Out-Null } catch { $objectJsonRejected = $true }
Assert $objectJsonRejected 'JSON argument list must reject objects'
$nullJsonRejected = $false
try { ConvertFrom-LauncherArgumentsJson -Json '[null]' | Out-Null } catch { $nullJsonRejected = $true }
Assert $nullJsonRejected 'JSON argument list must reject null items'
$malformedJsonRejected = $false
try { ConvertFrom-LauncherArgumentsJson -Json '["unterminated]' | Out-Null } catch { $malformedJsonRejected = $true }
Assert $malformedJsonRejected 'JSON argument list must reject malformed JSON'
$fixtureDir = New-LauncherTestDirectory
$backupRoot = Join-Path $fixtureDir 'backup.lnk'
try {
    $backupPath = Get-UniqueBackupPath -TargetPath $backupRoot
    Assert ($backupPath -eq "$backupRoot.bak") 'first shortcut backup path'
    Set-Content -LiteralPath $backupPath -Value 'existing' -Encoding ASCII
    $backupPath2 = Get-UniqueBackupPath -TargetPath $backupRoot
    Assert ($backupPath2 -eq "$backupRoot.bak.1") 'backup path must not overwrite existing backup'
} finally {
    Remove-LauncherTestDirectory $fixtureDir
}
$safeShortcut = Get-DesktopShortcutPath -ShortcutName 'Antigravity (Auto Proxy).lnk'
Assert ($safeShortcut -eq (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Antigravity (Auto Proxy).lnk')) 'desktop shortcut path resolution'
$shortcutNameRejected = $false
try { Get-DesktopShortcutPath -ShortcutName '..\outside.lnk' | Out-Null } catch { $shortcutNameRejected = $true }
Assert $shortcutNameRejected 'shortcut path traversal must be rejected'
& (Join-Path $PSScriptRoot 'Test-Discovery.ps1')
$netstatFixture = ConvertFrom-NetstatListenerLine -Line '  TCP    127.0.0.1:7897      0.0.0.0:0      LISTENING       1234'
Assert ($netstatFixture.LocalAddress -eq '127.0.0.1' -and $netstatFixture.LocalPort -eq 7897 -and $netstatFixture.OwningProcess -eq 1234) 'netstat listener fallback parsing'
$netstatV6Fixture = ConvertFrom-NetstatListenerLine -Line '  TCPv6  [::1]:7898        [::]:0         LISTENING       2345'
Assert ($netstatV6Fixture.LocalAddress -eq '::1' -and $netstatV6Fixture.LocalPort -eq 7898 -and $netstatV6Fixture.OwningProcess -eq 2345) 'netstat IPv6 listener fallback parsing'
$netstatInvalid = ConvertFrom-NetstatListenerLine -Line '  UDP    127.0.0.1:7897      *:*'
Assert ($null -eq $netstatInvalid) 'netstat parser must reject non-TCP rows'
$localizedState = -join [char[]](0x6b63,0x5728,0x4fa6,0x542c)
$netstatLocalized = ConvertFrom-NetstatListenerLine -Line "  TCP    127.0.0.1:7899      0.0.0.0:0      $localizedState       12"
Assert ($netstatLocalized.LocalPort -eq 7899 -and $netstatLocalized.OwningProcess -eq 12) 'localized netstat LISTEN row'
$netstatWildcardV6 = ConvertFrom-NetstatListenerLine -Line '  TCPv6  [::]:443        [::]:0         LISTENING       7'
Assert ($netstatWildcardV6.LocalAddress -eq '::' -and $netstatWildcardV6.LocalPort -eq 443) 'wildcard IPv6 netstat row'
$netstatBadPid = ConvertFrom-NetstatListenerLine -Line '  TCP    127.0.0.1:7897      0.0.0.0:0      LISTENING       abc'
Assert ($null -eq $netstatBadPid) 'malformed netstat PID must be rejected'
$listenerSnapshot = @(Get-LocalTcpListeners -LocalPort 65535)
Assert ($null -ne $listenerSnapshot) 'empty listener snapshots must be safe to enumerate'
$ownerEvidence = Get-ProxyOwnerEvidence -ProcessId $PID
Assert ($ownerEvidence.ProcessId -eq $PID -and $ownerEvidence.Reason -ne 'process_not_found') 'proxy owner evidence lookup'
$windowsHttpsEntry = ConvertFrom-WindowsProxyServerEntry -Value 'https=127.0.0.1:8443'
Assert ($windowsHttpsEntry.Kind -eq 'https' -and $windowsHttpsEntry.Proxy -eq 'https://127.0.0.1:8443') 'Windows HTTPS proxy scheme must be preserved'
$windowsSocksEntry = ConvertFrom-WindowsProxyServerEntry -Value 'socks5h=127.0.0.1:1080'
Assert ($windowsSocksEntry.Kind -eq 'socks5h' -and $windowsSocksEntry.Proxy -eq 'socks5://127.0.0.1:1080') 'Windows SOCKS proxy scheme normalization'
$windowsPlainEntry = ConvertFrom-WindowsProxyServerEntry -Value '127.0.0.1:7890'
Assert ($windowsPlainEntry.Kind -eq 'http' -and $windowsPlainEntry.Proxy -eq 'http://127.0.0.1:7890') 'unqualified Windows proxy entries should default to HTTP'
$windowsUnsafeEntry = ConvertFrom-WindowsProxyServerEntry -Value "https=127.0.0.1:8443`nX"
Assert ($null -eq $windowsUnsafeEntry) 'Windows proxy entries must reject newlines'
$tlsName = ConvertTo-ProxyTlsServerName -Uri ([Uri]::new('https://Example.TEST:8443'))
Assert ($tlsName -eq 'example.test') 'TLS server names should be lower-case DNS names'
$tlsIpv6Name = ConvertTo-ProxyTlsServerName -Uri ([Uri]::new('https://[0000:0000:0000:0000:0000:0000:0000:0001]:8443'))
Assert ($tlsIpv6Name -eq '::1') 'TLS server names should normalize IPv6 literals'
$connectHost = ConvertTo-ProxyConnectHost -Uri ([Uri]::new('http://[2001:db8::10]:8080'))
Assert ($connectHost -eq '2001:db8::10') 'IPv6 proxy connections must preserve the URI host'
$localhostConnectHost = ConvertTo-ProxyConnectHost -Uri ([Uri]::new('http://localhost:8080'))
Assert ($localhostConnectHost -eq '127.0.0.1') 'localhost proxy connections should use IPv4 loopback'
$candidateA = New-ProxyCandidate -Value 'http://127.0.0.1:7897' -Source 'Windows proxy'
$candidateB = New-ProxyCandidate -Value 'http://127.0.0.1:7897' -Source 'Clash runtime'
$mergedCandidates = @(Merge-ProxyCandidates -Candidates @($candidateA, $candidateB))
Assert ($mergedCandidates.Count -eq 1 -and @($mergedCandidates[0].Sources).Count -eq 2) 'duplicate proxy candidates must preserve sources'
Assert ((Get-ProxyCandidateIdentity -Candidate $candidateA) -eq 'http://127.0.0.1:7897') 'proxy candidate identity should be canonical'
$orderedCandidates = @(Merge-ProxyCandidates -Candidates @((New-ProxyCandidate -Value 'http://127.0.0.1:7896' -Source 'first'), (New-ProxyCandidate -Value 'http://127.0.0.1:7895' -Source 'second')))
Assert ($orderedCandidates.Count -eq 2 -and $orderedCandidates[0].Port -eq 7896 -and $orderedCandidates[1].Port -eq 7895) 'proxy candidate order must be deterministic'
Assert ((ConvertFrom-ClashPortValue -Value '"7897"') -eq 7897) 'quoted Clash port parsing'
Assert ((ConvertFrom-ClashPortValue -Value "'7898'") -eq 7898) 'single-quoted Clash port parsing'
Assert ($null -eq (ConvertFrom-ClashPortValue -Value '70000')) 'invalid Clash port range'
$probeTarget = ConvertTo-ProxyProbeTarget -Target 'example.test:8443'
Assert ($probeTarget -eq 'example.test:8443') 'proxy probe target parsing'
Assert ((ConvertTo-ProxyProbeTarget -Target 'WWW.Example.TEST:443') -eq 'www.example.test:443') 'proxy probe hostname normalization'
Assert ((ConvertTo-ProxyProbeTarget -Target '[0000:0000:0000:0000:0000:0000:0000:0001]:443') -eq '[::1]:443') 'proxy probe IPv6 normalization'
$probeTargetRejected = $false
try { ConvertTo-ProxyProbeTarget -Target 'https://example.test:8443/path' | Out-Null } catch { $probeTargetRejected = $true }
Assert $probeTargetRejected 'proxy probe target must reject URL paths'
$launcherResult = New-LauncherResult -Version '0.6.2' -ProxyUrl 'http://127.0.0.1:7897' -ProxySource 'test' -ProxySources @('test', 'fixture') -ProxyPort 7897
Assert ($launcherResult.proxySources.Count -eq 2 -and $launcherResult.validateOnly) 'structured launcher result helper'
Assert ($launcherResult.proxyTransportScheme -eq $null) 'launcher result should keep optional transport metadata null by default'
Assert ((Get-LauncherErrorCode -Message 'No verified local proxy listener found.') -eq 'proxy_not_found') 'stable proxy error code'
Assert ((Get-LauncherErrorCode -Message 'ProxyProbeTarget must be a host:port pair.') -eq 'probe_target_invalid') 'stable probe error code'
Assert ((Get-LauncherErrorCode -Message 'tls_handshake_failed') -eq 'proxy_tls_failed') 'stable TLS error code'
Assert ((Get-LauncherErrorCode -Message 'probe_timeout') -eq 'proxy_timeout') 'stable proxy timeout error code'
Assert ((Get-LauncherErrorCode -Message 'tcp_connect_failed') -eq 'proxy_tcp_connect_failed') 'stable TCP connect error code'
Assert ((Get-LauncherErrorCode -Message 'Proxy protocol validation failed [http_auth_required]: credentials') -eq 'proxy_auth_required') 'detailed protocol error code'
Assert ((Get-LauncherErrorCode -Message 'Proxy listener validation failed [listener_api_unavailable]: unavailable') -eq 'proxy_listener_invalid') 'detailed listener error code'
Assert ($null -eq (Get-LauncherErrorCode -Message '')) 'empty launcher error code'
Assert ((Get-LauncherErrorCode -Message 'unexpected failure') -eq 'launcher_error') 'unknown launcher error code'
$timeoutRejected = $false
try { Assert-ProxyTimeoutMilliseconds -TimeoutMilliseconds 99 | Out-Null } catch { $timeoutRejected = $true }
Assert $timeoutRejected 'proxy timeout helper must reject values below the safety bound'
Assert ((Assert-ProxyTimeoutMilliseconds -TimeoutMilliseconds 500) -eq 500) 'proxy timeout helper should preserve valid values'
$failureStatusScript = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
$failureStatus = & $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $failureStatusScript -Proxy 'http://127.0.0.1:1' -ProxyTimeoutMilliseconds 100 -NoConfig -AsJson | ConvertFrom-Json
Assert ($failureStatus.proxyErrorCode -eq 'proxy_listener_invalid') 'status structured proxy failure code'
$rejected = $false
try { ConvertTo-ProxyUri -Proxy 'http://example.invalid:8080' | Out-Null } catch { $rejected = $true }
Assert $rejected 'remote proxy must be rejected by default'
$portRejected = $false
try { ConvertTo-ProxyUri -Proxy 'http://127.0.0.1:65536' | Out-Null } catch { $portRejected = $true }
Assert $portRejected 'out-of-range proxy port must be rejected'
$pathRejected = $false
try { ConvertTo-ProxyUri -Proxy 'http://127.0.0.1:7890/path' | Out-Null } catch { $pathRejected = $true }
Assert $pathRejected 'proxy URL path must be rejected'
$remoteValidation = Get-ProxyListenerValidation -Candidate ([pscustomobject]@{
    Uri = ConvertTo-ProxyUri -Proxy 'http://example.invalid:8080' -AllowRemote
    Source = 'test'
    Port = 8080
})
Assert (-not $remoteValidation.Ok -and $remoteValidation.Reason -eq 'non_local_host') 'listener validation should explain remote rejection'
& (Join-Path $PSScriptRoot 'Test-Protocols.ps1')
& (Join-Path $PSScriptRoot 'Test-Resolution.ps1')

Write-Host '[4/6] NO_PROXY preservation'
$noProxy = Get-ProcessNoProxyValue
Assert ($noProxy -match '(^|,)localhost(,|$)') 'localhost missing from NO_PROXY'
Assert ($noProxy -match '(^|,)127\.0\.0\.1(,|$)') '127.0.0.1 missing from NO_PROXY'
Assert ($noProxy -split ',' -contains '::1') '::1 missing from NO_PROXY'
$overrideValues = @(ConvertFrom-WindowsProxyOverride -Value '<local>;*.example.test; localhost')
Assert ($overrideValues -contains 'localhost' -and $overrideValues -contains '*.example.test') 'Windows ProxyOverride conversion'
$windowsBypass = @(Get-WindowsProxyBypassValue)
Assert ($null -ne $windowsBypass) 'missing Windows ProxyOverride must be tolerated'
$noProxyTokens = @(ConvertFrom-NoProxyValue -Values @('EXAMPLE.test,example.test;*.example.test', '::1'))
Assert ($noProxyTokens.Count -eq 4 -and $noProxyTokens[0] -eq 'EXAMPLE.test') 'NO_PROXY separator normalization'
$orderedNoProxyA = @(ConvertTo-DeterministicNoProxyTokens -Values @('EXAMPLE.test,localhost', '127.0.0.1;example.test'))
$orderedNoProxyB = @(ConvertTo-DeterministicNoProxyTokens -Values @('example.test;127.0.0.1', 'localhost,EXAMPLE.test'))
Assert (($orderedNoProxyA -join ',') -ceq ($orderedNoProxyB -join ',') -and $orderedNoProxyA.Count -eq 3) 'NO_PROXY normalization must be deterministic'
& (Join-Path $PSScriptRoot 'Test-Shortcuts.ps1')
& (Join-Path $PSScriptRoot 'Test-WorkflowPolicy.ps1')
$workflowScript = Join-Path $root 'scripts\Test-Workflow.ps1'
$workflowCheck = & $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $workflowScript | ConvertFrom-Json
Assert ($workflowCheck.valid -and $workflowCheck.dynamicShellExpression -eq $false) 'static workflow check'
Assert ($workflowCheck.missing.Count -eq 0) 'workflow policy requirements'
Assert ($workflowCheck.unsafeTrigger -eq $false) 'workflow must not use pull_request_target'
Assert ($workflowCheck.missingJobs.Count -eq 0 -and $workflowCheck.releaseGateNeedsBoth) 'workflow required job graph'
Assert $workflowCheck.concurrencyConfigured 'workflow should cancel superseded runs'
Assert ($workflowCheck.timeoutPolicyConfigured -and $workflowCheck.timeoutCount -eq 3 -and $workflowCheck.readOnlyPermissions) 'workflow timeout and permission policy'
if (Get-Command pwsh.exe -ErrorAction SilentlyContinue) {
    $contractScript = Join-Path $root 'scripts\Test-JsonContract.ps1'
    $contractCheck = & $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $contractScript -AsJson | ConvertFrom-Json
    Assert ($contractCheck.valid -and $contractCheck.status.Count -eq 2 -and $contractCheck.launcherError.Count -eq 2) 'cross-PowerShell JSON contract'
    Assert ($contractCheck.status[0].paths.Count -gt $contractCheck.status[0].properties.Count -and $contractCheck.launcherError[0].paths.Count -eq $contractCheck.launcherError[0].properties.Count) 'nested JSON contract paths'
}
$documentationScript = Join-Path $root 'scripts\Test-Documentation.ps1'
$documentationCheck = & $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $documentationScript -ExpectedVersion (Get-Content (Join-Path $root 'VERSION') -Raw).Trim() -AsJson | ConvertFrom-Json
Assert ($documentationCheck.valid -and $documentationCheck.releaseDocumentHeading -and $documentationCheck.testingGuideMentionsReleaseGate -and $documentationCheck.testingGuideMentionsBothHosts) 'version and documentation consistency'
$healthScript = Join-Path $root 'scripts\Get-RepositoryHealth.ps1'
$health = & $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $healthScript -AsJson | ConvertFrom-Json
Assert ($health.version -eq (Get-Content (Join-Path $root 'VERSION') -Raw).Trim() -and $health.trackedFileCount -gt 5 -and $health.head) 'repository health summary'
Assert ($health.PSObject.Properties.Name -contains 'headTags' -and $health.PSObject.Properties.Name -contains 'upstreamRelation' -and $health.upstreamRelation -in @('in_sync', 'ahead', 'behind', 'diverged', 'unavailable')) 'repository health relation metadata'
Assert ($health.PSObject.Properties.Name -contains 'originUrl' -and $health.PSObject.Properties.Name -contains 'upstreamUrl' -and $health.remoteProvenance -in @('origin_and_upstream', 'origin_only', 'unavailable')) 'repository remote provenance metadata'
if ($health.upstreamAvailable) {
    Assert ($health.originAvailable -and $health.originUrl -and $health.upstreamUrl -and $health.remoteProvenance -eq 'origin_and_upstream' -and $health.aheadOfUpstream -ge 1 -and $health.behindUpstream -ge 0) 'repository health should report upstream divergence when the ref exists'
} else {
    Assert ($null -eq $health.upstreamHead -and $null -eq $health.aheadOfUpstream -and $null -eq $health.behindUpstream) 'repository health should tolerate an absent optional upstream ref'
}
& (Join-Path $PSScriptRoot 'Test-ReleaseTags.ps1')
$metadataScript = Join-Path $root 'scripts\Test-ReleaseMetadata.ps1'
$releaseMetadata = & $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $metadataScript -ExpectedVersion (Get-Content (Join-Path $root 'VERSION') -Raw).Trim() -AsJson | ConvertFrom-Json
Assert ($releaseMetadata.versionMatches -and $releaseMetadata.changelogEntry -and $releaseMetadata.tagName) 'release metadata summary'
$priorTagMetadata = & $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $metadataScript -ExpectedVersion (Get-Content (Join-Path $root 'VERSION') -Raw).Trim() -TagName v1.2.6 -AsJson | ConvertFrom-Json
Assert ($priorTagMetadata.tagExists -and $priorTagMetadata.tagType -eq 'tag' -and $priorTagMetadata.tagAnnotated -and $priorTagMetadata.tagSubject -and $priorTagMetadata.tagSubjectContract) 'annotated release tag metadata'
$releaseScript = Join-Path $root 'scripts\Test-Release.ps1'
$releaseSource = Get-Content -LiteralPath $releaseScript -Raw
Assert ($releaseSource -match '(?m)\[switch\]\$RunBothPowerShell') 'release gate should expose cross-version test control'
$oldNoProxy = [Environment]::GetEnvironmentVariable('NO_PROXY', 'Process')
try {
    $env:NO_PROXY = 'example.test'
    $preserved = Get-ProcessNoProxyValue
    Assert ($preserved -split ',' -contains 'example.test') 'existing NO_PROXY entry was lost'
} finally {
    if ($null -eq $oldNoProxy) { Remove-Item Env:NO_PROXY -ErrorAction SilentlyContinue }
    else { $env:NO_PROXY = $oldNoProxy }
}

Write-Host '[5/6] Environment injection without parent mutation'
& (Join-Path $PSScriptRoot 'Test-LauncherArguments.ps1')
$before = [Environment]::GetEnvironmentVariable('HTTP_PROXY', 'Process')
$fixtureDir = New-LauncherTestDirectory
$output = Join-Path $fixtureDir 'child.txt'
try {
    $rawArguments = '/d /c echo %HTTP_PROXY%>"' + $output + '"'
    $child = $null
    $child = Start-AntigravityWithProxy -AppPath $env:ComSpec -ProxyUrl 'http://127.0.0.1:7890' -Arguments $rawArguments
    if (-not $child.WaitForExit(5000)) { throw 'test child did not exit' }
    Assert ((Get-Content -LiteralPath $output -Raw).Trim() -eq 'http://127.0.0.1:7890') 'child did not inherit HTTP_PROXY'
    Assert ([Environment]::GetEnvironmentVariable('HTTP_PROXY', 'Process') -eq $before) 'parent HTTP_PROXY changed'
} finally {
    if ($child) { $child.Dispose() }
    Remove-LauncherTestDirectory $fixtureDir
}

Write-Host '[6/6] Status, diagnostics and release artifacts'
if ($Live) { & (Join-Path $PSScriptRoot 'Test-LiveProxy.ps1') }
$statusScript = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
$statusJson = & $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -Proxy 'http://127.0.0.1:1' -NoConfig -AsJson | ConvertFrom-Json
Assert ($statusJson.resultSchemaVersion -eq 1 -and $statusJson.resultType -eq 'status' -and $statusJson.version -eq (Get-Content (Join-Path $root 'VERSION') -Raw).Trim()) 'status version reporting'
Assert ($null -ne $statusJson.persistentProxyVariables) 'status persistent proxy summary'
$statusSkipped = & $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -NoConfig -Proxy 'http://127.0.0.1:1' -SkipAppCheck -AsJson | ConvertFrom-Json
Assert ($statusSkipped.appCheckSkipped -and $statusSkipped.healthScope -eq 'proxy_only' -and -not $statusSkipped.appFound -and $null -eq $statusSkipped.appError) 'status should support skipping optional app discovery'
Assert ((@($statusSkipped.healthCriteria) -contains 'proxy_protocol') -and $statusSkipped.healthChecks.proxyProtocol -eq $false) 'proxy-only status should expose matching health criteria'
Assert ($statusSkipped.noProxyTokenCount -ge 3 -and $statusSkipped.noProxyHasLocalhost -and $statusSkipped.noProxyHasLoopbackIpv4 -and $statusSkipped.noProxyHasLoopbackIpv6) 'status should report safe NO_PROXY metadata'
$startScript = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$launcherErrorLines = @(& $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $startScript -Proxy 'http://127.0.0.1:1' -ProxyTimeoutMilliseconds 100 -NoConfig -ValidateOnly -AsJson 2>$null)
$launcherErrorExit = $LASTEXITCODE
$launcherError = ($launcherErrorLines -join "`n") | ConvertFrom-Json
Assert ($launcherErrorExit -ne 0 -and $launcherError.resultSchemaVersion -eq 1 -and $launcherError.resultType -eq 'error' -and $launcherError.errorCode -eq 'proxy_listener_invalid') 'launcher JSON errors should be structured'
& (Join-Path $PSScriptRoot 'Test-ReleaseManifest.ps1')
& (Join-Path $PSScriptRoot 'Test-LauncherPackage.ps1')
$diagnoseScript = Join-Path $root 'scripts\diagnose.ps1'
$savedErrorActionPreference = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
try {
    $diagnoseFailure = @(& $testEngine -NoLogo -NoProfile -ExecutionPolicy Bypass -File $diagnoseScript -EndpointUrl 'http://example.invalid/token' -AsJson 2>&1)
    $diagnoseExitCode = $LASTEXITCODE
} finally {
    $ErrorActionPreference = $savedErrorActionPreference
}
Assert ($diagnoseExitCode -ne 0 -and ($diagnoseFailure -join "`n") -match 'HTTPS') 'diagnose must reject non-HTTPS endpoints'
& (Join-Path $PSScriptRoot 'Test-Diagnostics.ps1')

$scenarioScript = Join-Path $PSScriptRoot 'Test-Scenarios.ps1'
if ($ReportScenarios) {
    $counts = & $scenarioScript -AsJson | ConvertFrom-Json
    $data = $counts | Select-Object version,hostVersion,series,passed,assertions
    Write-Output ('LAUNCHER_SCENARIOS=' + ($data | ConvertTo-Json -Depth 3 -Compress))
} else {
    & $scenarioScript
}
Write-Host 'All launcher tests passed.' -ForegroundColor Green
exit 0
