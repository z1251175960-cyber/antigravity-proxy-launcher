[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$common = Join-Path $root 'scripts\ProxyLauncher.Common.ps1'
. $common

function Assert([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw "ASSERT FAILED: $Message" }
}

function Test-ProtocolFixture {
    param([ValidateSet('http', 'https', 'socks5')] [string]$Scheme, [switch]$Fragmented, [switch]$AuthRequired, [switch]$PassThru, [switch]$AllowFailure)
    # Ask the OS for an ephemeral port instead of guessing in a shared runner
    # range; this avoids rare collisions with a real proxy or another test.
    $portProbe = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Parse('127.0.0.1'), 0)
    $portProbe.Start()
    try { $port = ([Net.IPEndPoint]$portProbe.LocalEndpoint).Port } finally { $portProbe.Stop() }
    $fixtureArguments = @($port, $Scheme, [bool]$Fragmented.IsPresent, [bool]$AuthRequired.IsPresent)
    $job = Start-Job -ArgumentList $fixtureArguments -ScriptBlock {
        param($port, $scheme, $fragmented, $authRequired)
        $fragmentedFlag = [Convert]::ToBoolean($fragmented)
        $authRequiredFlag = [Convert]::ToBoolean($authRequired)
        $listener = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Parse('127.0.0.1'), $port)
        try {
            $listener.Start()
            Write-Output 'bound'
            $client = $listener.AcceptTcpClient()
            try {
                $stream = $client.GetStream()
                $buffer = New-Object byte[] 2048
                $null = $stream.Read($buffer, 0, $buffer.Length)
                if ($scheme -eq 'http') {
                    $status = if ($authRequiredFlag) { 407 } else { 200 }
                    $reason = if ($authRequiredFlag) { 'Proxy Authentication Required' } else { 'Connection Established' }
                    $response = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 $status $reason`r`n`r`n")
                } else {
                    $response = [byte[]](5, $(if ($authRequiredFlag) { 2 } else { 0 }))
                }
                if ($fragmentedFlag) {
                    foreach ($byte in $response) {
                        $stream.Write([byte[]]@($byte), 0, 1)
                        $stream.Flush()
                        Start-Sleep -Milliseconds 5
                    }
                } else {
                    $stream.Write($response, 0, $response.Length)
                }
            } finally { $client.Dispose() }
        } finally { $listener.Stop() }
    }
    try {
        # Wait for the isolated job to bind instead of guessing a startup
        # delay; this keeps the one-connection fixture reliable on busy CI.
        $ready = $false
        for ($wait = 0; $wait -lt 200; $wait++) {
            $jobOutput = @(Receive-Job -Job $job -Keep -ErrorAction SilentlyContinue)
            if ($jobOutput | Where-Object { [string]$_ -like 'bound*' }) { $ready = $true; break }
            if ($job.State -in @('Failed', 'Stopped', 'Blocked')) { break }
            Start-Sleep -Milliseconds 25
        }
        if (-not $ready) { throw "Protocol fixture failed to bind for $Scheme." }
        $candidate = [pscustomobject]@{
            Uri = [Uri]::new("${Scheme}://127.0.0.1:$port")
            Source = 'test fixture'
            Port = $port
        }
        $result = $null
        $firstFailure = $null
        for ($attempt = 0; $attempt -lt 20; $attempt++) {
            $result = Test-ProxyProtocol -Candidate $candidate -TimeoutMilliseconds 500
            if ($result.Ok) { return $(if ($PassThru) { $result } else { $true }) }
            if ($null -eq $firstFailure -or $result.Code -eq 'tls_handshake_failed') { $firstFailure = $result }
            Start-Sleep -Milliseconds 50
        }
        if ($AllowFailure) { return $(if ($PassThru) { $firstFailure } else { $false }) }
        throw "Protocol fixture failed for $Scheme`: $($result.Detail)"
    } finally {
        Stop-Job -Job $job -ErrorAction SilentlyContinue
        Remove-Job -Job $job -Force -ErrorAction SilentlyContinue
    }
}

Write-Host '[1/6] PowerShell parse checks'
$version = Get-LauncherVersion
Assert ($version -eq (Get-Content (Join-Path $root 'VERSION') -Raw).Trim()) 'bounded semantic version helper'
foreach ($file in Get-ChildItem (Join-Path $root 'scripts') -Filter '*.ps1' -File) {
    $tokens = $null
    $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors) | Out-Null
    Assert ($errors.Count -eq 0) "$($file.Name): $($errors | ForEach-Object Message -join '; ')"
}

Write-Host '[2/6] Antigravity path validation'
$exampleConfig = Get-Content -LiteralPath (Join-Path $root 'launcher.example.json') -Raw | ConvertFrom-Json
Assert ($exampleConfig.SchemaVersion -eq 1 -and $exampleConfig.ProxyTimeoutMilliseconds -eq 1500 -and $exampleConfig.ChromiumBypassList) 'example configuration schema'
$foundApp = $null
try { $foundApp = Find-AntigravityPath } catch { Write-Host '  Antigravity is not installed in this test environment; using a fixture.' }
$fixtureApp = $null
$fixtureDir = $null
if (-not $foundApp) {
    $fixtureDir = Join-Path ([IO.Path]::GetTempPath()) "antigravity-fixture-$PID"
    New-Item -ItemType Directory -Path $fixtureDir -Force | Out-Null
    $fixtureApp = Join-Path $fixtureDir 'Antigravity.exe'
    Set-Content -LiteralPath $fixtureApp -Value 'fixture' -Encoding ASCII
    $foundApp = Find-AntigravityPath -ExplicitPath $fixtureApp
}
Assert ([IO.Path]::GetFileName($foundApp) -ieq 'Antigravity.exe') 'app path resolution'
$pathRejected = $false
try { Find-AntigravityPath -ExplicitPath 'relative\Antigravity.exe' | Out-Null } catch { $pathRejected = $true }
Assert $pathRejected 'relative app path must be rejected'
if ($fixtureDir -and (Test-Path -LiteralPath $fixtureDir)) { Remove-Item -LiteralPath $fixtureDir -Recurse -Force }

$tempConfig = Join-Path ([IO.Path]::GetTempPath()) "antigravity-config-test-$PID.json"
try {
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
    $configuredStatus = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -Proxy 'http://127.0.0.1:7890' -ConfigPath $tempConfig -AsJson | ConvertFrom-Json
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
    $invalidStatus = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -Proxy 'http://127.0.0.1:1' -ConfigPath $tempConfig -AsJson | ConvertFrom-Json
    Assert ($invalidStatus.configErrorCode -eq 'configuration_invalid' -and $invalidStatus.configErrorContext -eq 'unknown_field') 'status should expose a stable configuration error context'
} finally {
    if (Test-Path -LiteralPath $tempConfig) { Remove-Item -LiteralPath $tempConfig -Force }
}
$boundedFile = Join-Path ([IO.Path]::GetTempPath()) "antigravity-bounded-test-$PID.txt"
try {
    Set-Content -LiteralPath $boundedFile -Value ('x' * 2048) -Encoding ASCII
    $boundedRejected = $false
    try { Read-BoundedTextFile -Path $boundedFile -MaxBytes 1024 -RetryCount 5 | Out-Null } catch { $boundedRejected = $true }
    Assert $boundedRejected 'oversized text input must be rejected'
    Set-Content -LiteralPath $boundedFile -Value 'retry-safe' -Encoding UTF8
    Assert ((Read-BoundedTextFile -Path $boundedFile -RetryCount 1 -RetryDelayMilliseconds 1).Trim() -eq 'retry-safe') 'bounded text retry read'
} finally {
    if (Test-Path -LiteralPath $boundedFile) { Remove-Item -LiteralPath $boundedFile -Force }
}

Write-Host '[3/6] Proxy URL validation'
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
$backupRoot = Join-Path ([IO.Path]::GetTempPath()) "antigravity-backup-test-$PID.lnk"
try {
    $backupPath = Get-UniqueBackupPath -TargetPath $backupRoot
    Assert ($backupPath -eq "$backupRoot.bak") 'first shortcut backup path'
    Set-Content -LiteralPath $backupPath -Value 'existing' -Encoding ASCII
    $backupPath2 = Get-UniqueBackupPath -TargetPath $backupRoot
    Assert ($backupPath2 -eq "$backupRoot.bak.1") 'backup path must not overwrite existing backup'
} finally {
    Get-ChildItem -LiteralPath ([IO.Path]::GetDirectoryName($backupRoot)) -Filter (([IO.Path]::GetFileName($backupRoot)) + '.bak*') -File -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
}
$safeShortcut = Get-DesktopShortcutPath -ShortcutName 'Antigravity (Auto Proxy).lnk'
Assert ($safeShortcut -eq (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Antigravity (Auto Proxy).lnk')) 'desktop shortcut path resolution'
$shortcutNameRejected = $false
try { Get-DesktopShortcutPath -ShortcutName '..\outside.lnk' | Out-Null } catch { $shortcutNameRejected = $true }
Assert $shortcutNameRejected 'shortcut path traversal must be rejected'
$netstatFixture = ConvertFrom-NetstatListenerLine -Line '  TCP    127.0.0.1:7897      0.0.0.0:0      LISTENING       1234'
Assert ($netstatFixture.LocalAddress -eq '127.0.0.1' -and $netstatFixture.LocalPort -eq 7897 -and $netstatFixture.OwningProcess -eq 1234) 'netstat listener fallback parsing'
$netstatV6Fixture = ConvertFrom-NetstatListenerLine -Line '  TCPv6  [::1]:7898        [::]:0         LISTENING       2345'
Assert ($netstatV6Fixture.LocalAddress -eq '::1' -and $netstatV6Fixture.LocalPort -eq 7898 -and $netstatV6Fixture.OwningProcess -eq 2345) 'netstat IPv6 listener fallback parsing'
$netstatInvalid = ConvertFrom-NetstatListenerLine -Line '  UDP    127.0.0.1:7897      *:*'
Assert ($null -eq $netstatInvalid) 'netstat parser must reject non-TCP rows'
$netstatLocalized = ConvertFrom-NetstatListenerLine -Line '  TCP    127.0.0.1:7899      0.0.0.0:0      正在侦听       12'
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
$discoveryReport = Get-ProxyDiscoveryReport -TimeoutMilliseconds 100 -ConnectTarget 'example.test:8443'
Assert ($null -ne $discoveryReport.attempts -and $discoveryReport.candidateCount -ge 0 -and $discoveryReport.timeoutMilliseconds -eq 100) 'proxy discovery report shape'
 $boundedDiscoveryReport = Get-ProxyDiscoveryReport -TimeoutMilliseconds 100 -ConnectTarget 'example.test:8443' -MaxCandidates 1
Assert ($boundedDiscoveryReport.candidateLimit -eq 1 -and $boundedDiscoveryReport.candidateCount -le 1 -and $boundedDiscoveryReport.discoveredCandidateCount -ge $boundedDiscoveryReport.candidateCount) 'proxy discovery candidate bound'
if (@($discoveryReport.attempts).Count -gt 0) {
Assert ($discoveryReport.attempts[0].ordinal -eq 1 -and $discoveryReport.attempts[0].sourceCount -ge 1 -and $discoveryReport.attempts[0].scheme -and $discoveryReport.attempts[0].identity -and $discoveryReport.attempts[0].PSObject.Properties.Name -contains 'protocolCode' -and $discoveryReport.attempts[0].PSObject.Properties.Name -contains 'ownerProcessName' -and $discoveryReport.attempts[0].PSObject.Properties.Name -contains 'listenerCount' -and $discoveryReport.attempts[0].elapsedMilliseconds -ge 0) 'discovery attempts should expose ordering, sources, owner, transport details, and timing'
}
Assert ($discoveryReport.elapsedMilliseconds -ge 0) 'discovery report should expose bounded total timing'
Assert ($discoveryReport.rejectedCount -eq ($discoveryReport.candidateCount - $discoveryReport.acceptedCount) -and $discoveryReport.hasAcceptedCandidate -eq ($discoveryReport.acceptedCount -gt 0)) 'discovery report should expose stable summary fields'
Assert ($null -ne $discoveryReport.protocolCodeCounts) 'discovery report should expose protocol code aggregation'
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
$failureStatus = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $failureStatusScript -Proxy 'http://127.0.0.1:1' -ProxyTimeoutMilliseconds 100 -NoConfig -AsJson | ConvertFrom-Json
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
$remoteProtocolRejected = $false
try { Resolve-LocalProxy -Proxy 'http://example.invalid:8080' -AllowRemoteProxy -TimeoutMilliseconds 100 | Out-Null } catch { $remoteProtocolRejected = $_.Exception.Message -match 'Remote proxy protocol validation failed' }
Assert $remoteProtocolRejected 'remote proxy mode must still validate the protocol'
Assert (Test-ProtocolFixture -Scheme http) 'HTTP CONNECT protocol fixture'
Assert (Test-ProtocolFixture -Scheme socks5) 'SOCKS5 protocol fixture'
$fragmentedHttp = Test-ProtocolFixture -Scheme http -Fragmented -PassThru
$fragmentedSocks = Test-ProtocolFixture -Scheme socks5 -Fragmented -PassThru
Assert ($fragmentedHttp.Ok -and $fragmentedHttp.Code -eq 'ok') 'fragmented HTTP CONNECT protocol fixture'
Assert ($fragmentedSocks.Ok -and $fragmentedSocks.Code -eq 'ok') 'fragmented SOCKS5 protocol fixture'
$plainHttpsResult = Test-ProtocolFixture -Scheme https -PassThru -AllowFailure
Assert (-not $plainHttpsResult.Ok -and $plainHttpsResult.Code -eq 'tls_handshake_failed') 'HTTPS proxy candidates must classify plaintext responses as TLS failures'
$httpAuthResult = Test-ProtocolFixture -Scheme http -AuthRequired -PassThru -AllowFailure
Assert (-not $httpAuthResult.Ok -and $httpAuthResult.Code -eq 'http_auth_required') 'HTTP 407 fixture must classify authentication rejection'
Assert ($httpAuthResult.StatusCode -eq 407) 'HTTP authentication fixture must expose status code metadata'
Assert ((Get-LauncherErrorCode -Message $httpAuthResult.Code) -eq 'proxy_auth_required') 'HTTP authentication rejection must map to stable launcher error code'
$socksAuthResult = Test-ProtocolFixture -Scheme socks5 -AuthRequired -PassThru -AllowFailure
Assert (-not $socksAuthResult.Ok -and $socksAuthResult.Code -eq 'socks5_auth_required') 'SOCKS5 auth-required fixture must classify authentication rejection'
Assert ((Get-LauncherErrorCode -Message $socksAuthResult.Code) -eq 'proxy_auth_required') 'SOCKS5 authentication rejection must map to stable launcher error code'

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
Assert (($orderedNoProxyA -join ',') -eq ($orderedNoProxyB -join ',') -and $orderedNoProxyA.Count -eq 3) 'NO_PROXY normalization must be deterministic'
$installScript = Join-Path $root 'scripts\install-auto.ps1'
$installPreview = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $installScript -WhatIf 2>&1
Assert ($LASTEXITCODE -eq 0 -and ($installPreview -join "`n") -match 'What if') 'shortcut WhatIf must not require Antigravity'
$shortcutMetadataScript = Join-Path $root 'scripts\Get-ShortcutMetadata.ps1'
$shortcutMetadata = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $shortcutMetadataScript -AsJson | ConvertFrom-Json
Assert ($null -ne $shortcutMetadata.exists -and $shortcutMetadata.shortcutPath) 'shortcut metadata report'
$uninstallScript = Join-Path $root 'scripts\uninstall-auto.ps1'
$uninstallPreview = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $uninstallScript -WhatIf -AsJson | ConvertFrom-Json
Assert ($uninstallPreview.action -in @('none', 'would_remove') -and $uninstallPreview.shortcutPath) 'structured shortcut removal preview'
$workflowScript = Join-Path $root 'scripts\Test-Workflow.ps1'
$workflowCheck = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $workflowScript | ConvertFrom-Json
Assert ($workflowCheck.valid -and $workflowCheck.dynamicShellExpression -eq $false) 'static workflow check'
Assert ($workflowCheck.missing.Count -eq 0) 'workflow policy requirements'
Assert ($workflowCheck.unsafeTrigger -eq $false) 'workflow must not use pull_request_target'
Assert ($workflowCheck.missingJobs.Count -eq 0 -and $workflowCheck.releaseGateNeedsBoth) 'workflow required job graph'
Assert $workflowCheck.concurrencyConfigured 'workflow should cancel superseded runs'
Assert ($workflowCheck.timeoutPolicyConfigured -and $workflowCheck.timeoutCount -eq 3 -and $workflowCheck.readOnlyPermissions) 'workflow timeout and permission policy'
$contractScript = Join-Path $root 'scripts\Test-JsonContract.ps1'
$contractCheck = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $contractScript -AsJson | ConvertFrom-Json
Assert ($contractCheck.valid -and $contractCheck.status.Count -eq 2 -and $contractCheck.launcherError.Count -eq 2) 'cross-PowerShell JSON contract'
Assert ($contractCheck.status[0].paths.Count -gt $contractCheck.status[0].properties.Count -and $contractCheck.launcherError[0].paths.Count -eq $contractCheck.launcherError[0].properties.Count) 'nested JSON contract paths'
$documentationScript = Join-Path $root 'scripts\Test-Documentation.ps1'
$documentationCheck = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $documentationScript -ExpectedVersion (Get-Content (Join-Path $root 'VERSION') -Raw).Trim() -AsJson | ConvertFrom-Json
Assert ($documentationCheck.valid -and $documentationCheck.releaseDocumentHeading -and $documentationCheck.testingGuideMentionsReleaseGate -and $documentationCheck.testingGuideMentionsBothHosts) 'version and documentation consistency'
$healthScript = Join-Path $root 'scripts\Get-RepositoryHealth.ps1'
$health = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $healthScript -AsJson | ConvertFrom-Json
Assert ($health.version -eq (Get-Content (Join-Path $root 'VERSION') -Raw).Trim() -and $health.trackedFileCount -gt 5 -and $health.head) 'repository health summary'
Assert ($health.PSObject.Properties.Name -contains 'headTags' -and $health.PSObject.Properties.Name -contains 'upstreamRelation' -and $health.upstreamRelation -in @('in_sync', 'ahead', 'behind', 'diverged', 'unavailable')) 'repository health relation metadata'
Assert ($health.PSObject.Properties.Name -contains 'originUrl' -and $health.PSObject.Properties.Name -contains 'upstreamUrl' -and $health.remoteProvenance -in @('origin_and_upstream', 'origin_only', 'unavailable')) 'repository remote provenance metadata'
if ($health.upstreamAvailable) {
    Assert ($health.originAvailable -and $health.originUrl -and $health.upstreamUrl -and $health.remoteProvenance -eq 'origin_and_upstream' -and $health.aheadOfUpstream -ge 1 -and $health.behindUpstream -ge 0) 'repository health should report upstream divergence when the ref exists'
} else {
    Assert ($null -eq $health.upstreamHead -and $null -eq $health.aheadOfUpstream -and $null -eq $health.behindUpstream) 'repository health should tolerate an absent optional upstream ref'
}
$metadataScript = Join-Path $root 'scripts\Test-ReleaseMetadata.ps1'
$releaseMetadata = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $metadataScript -ExpectedVersion (Get-Content (Join-Path $root 'VERSION') -Raw).Trim() -AsJson | ConvertFrom-Json
Assert ($releaseMetadata.versionMatches -and $releaseMetadata.changelogEntry -and $releaseMetadata.tagName) 'release metadata summary'
$priorTagMetadata = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $metadataScript -ExpectedVersion (Get-Content (Join-Path $root 'VERSION') -Raw).Trim() -TagName v1.2.6 -AsJson | ConvertFrom-Json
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
$before = [Environment]::GetEnvironmentVariable('HTTP_PROXY', 'Process')
$output = Join-Path ([IO.Path]::GetTempPath()) "antigravity-launch-test-$PID.txt"
try {
    $args = '/d /c echo %HTTP_PROXY%>"' + $output + '"'
    $child = $null
    $child = Start-AntigravityWithProxy -AppPath $env:ComSpec -ProxyUrl 'http://127.0.0.1:7890' -Arguments $args
    if (-not $child.WaitForExit(5000)) { throw 'test child did not exit' }
    Assert ((Get-Content -LiteralPath $output -Raw).Trim() -eq 'http://127.0.0.1:7890') 'child did not inherit HTTP_PROXY'
    Assert ([Environment]::GetEnvironmentVariable('HTTP_PROXY', 'Process') -eq $before) 'parent HTTP_PROXY changed'
} finally {
    if ($child) { $child.Dispose() }
    if (Test-Path -LiteralPath $output) { Remove-Item -LiteralPath $output -Force }
}

Write-Host '[6/6] Live auto-discovery (informational)'
$savedEnvironmentProxyValues = @{}
try {
    foreach ($name in 'HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY', 'http_proxy', 'https_proxy', 'all_proxy') {
        $savedEnvironmentProxyValues[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
        [Environment]::SetEnvironmentVariable($name, $null, 'Process')
    }
    $env:HTTP_PROXY = 'http://127.0.0.1:7899'
    $environmentCandidates = @(Get-ProxyCandidates | Where-Object { $_.Uri.Port -eq 7899 })
    Assert ($environmentCandidates.Count -eq 1 -and @($environmentCandidates[0].Sources) -contains 'Environment: HTTP_PROXY') 'environment proxy discovery'
} finally {
    foreach ($name in $savedEnvironmentProxyValues.Keys) { [Environment]::SetEnvironmentVariable($name, $savedEnvironmentProxyValues[$name], 'Process') }
}
try {
    $allCandidates = @(Get-ProxyCandidates)
    foreach ($discovered in $allCandidates) {
        Assert (@($discovered.Sources).Count -gt 0) 'discovered candidate must retain source metadata'
    }
    foreach ($socksCandidate in ($allCandidates | Where-Object Source -match 'socks-port')) {
        Assert ($socksCandidate.Uri.Scheme -eq 'socks5') 'Clash socks-port must remain a SOCKS5 candidate'
    }
    $candidate = Resolve-LocalProxy
    $protocol = Test-ProxyProtocol -Candidate $candidate
    Assert $protocol.Ok "live proxy protocol handshake failed: $($protocol.Detail)"
    $startScript = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
    $launchJson = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $startScript -Proxy $candidate.Uri.AbsoluteUri -NoConfig -ValidateOnly -AsJson | ConvertFrom-Json
Assert ($launchJson.resultSchemaVersion -eq 1 -and $launchJson.resultType -eq 'launcher' -and @($launchJson.proxyEnvironmentVariables) -contains 'HTTP_PROXY' -and @($launchJson.proxyEnvironmentVariables) -contains 'NO_PROXY' -and $launchJson.proxyValidation.Ok -and $launchJson.proxyValidation.ProtocolCode -eq 'ok' -and $launchJson.proxyTransportScheme -eq $candidate.Uri.Scheme -and $launchJson.proxyIdentity -eq (Get-ProxyCandidateIdentity -Candidate $candidate) -and $launchJson.proxySourceCount -ge 1 -and $launchJson.validateOnly -eq $true -and $launchJson.proxyPort -eq $candidate.Port -and $launchJson.version -eq (Get-Content (Join-Path $root 'VERSION') -Raw).Trim()) 'structured launcher output'
    $statusDetailed = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -Proxy $candidate.Uri.AbsoluteUri -NoConfig -AsJson | ConvertFrom-Json
    Assert ($null -ne $statusDetailed.proxyListenerValidation -and $statusDetailed.proxyListenerValidation.Ok -and $statusDetailed.proxyValidationOk -and $statusDetailed.proxyValidationReason -eq 'validated' -and $statusDetailed.proxyListenerCount -ge 1 -and $statusDetailed.proxyIdentity -eq (Get-ProxyCandidateIdentity -Candidate $candidate)) 'status listener validation and identity details'
    $proxyOnlyStatus = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -Proxy $candidate.Uri.AbsoluteUri -NoConfig -SkipAppCheck -AsJson | ConvertFrom-Json
    Assert ($proxyOnlyStatus.healthScope -eq 'proxy_only' -and $proxyOnlyStatus.healthy) 'skip app check should use proxy-only health semantics'
    $statusWithDiscovery = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -Proxy $candidate.Uri.AbsoluteUri -NoConfig -AsJson -IncludeDiscoveryReport | ConvertFrom-Json
    Assert ($null -ne $statusWithDiscovery.discoveryReport -and $statusWithDiscovery.discoveryReport.candidateCount -ge 0) 'status discovery report'
    $diagnoseLive = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'scripts\diagnose.ps1') -Proxy $candidate.Uri.AbsoluteUri -EndpointUrl 'https://example.invalid/token' -ProxyTimeoutMilliseconds 100 -RequestTimeoutSeconds 1 -AsJson | ConvertFrom-Json
    Assert ($diagnoseLive.selectedProxyIdentity -eq (Get-ProxyCandidateIdentity -Candidate $candidate) -and $diagnoseLive.selectedProxyTransportScheme -eq $candidate.Uri.Scheme -and $diagnoseLive.selectedProxyPort -eq $candidate.Port) 'diagnose should report selected proxy identity metadata'
    $statusCompact = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -Proxy $candidate.Uri.AbsoluteUri -NoConfig -Compact
    Assert (($statusCompact -join "`n") -match 'healthy=') 'compact status summary'
    Write-Host "  $($candidate.Uri.AbsoluteUri) from $($candidate.Source)"
} catch {
    Write-Warning "No live proxy was available; static tests still passed: $($_.Exception.Message)"
}

$statusScript = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
$statusJson = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -AsJson | ConvertFrom-Json
Assert ($statusJson.resultSchemaVersion -eq 1 -and $statusJson.resultType -eq 'status' -and $statusJson.version -eq (Get-Content (Join-Path $root 'VERSION') -Raw).Trim()) 'status version reporting'
Assert ($null -ne $statusJson.persistentProxyVariables) 'status persistent proxy summary'
$statusSkipped = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $statusScript -NoConfig -Proxy 'http://127.0.0.1:1' -SkipAppCheck -AsJson | ConvertFrom-Json
Assert ($statusSkipped.appCheckSkipped -and $statusSkipped.healthScope -eq 'proxy_only' -and -not $statusSkipped.appFound -and $null -eq $statusSkipped.appError) 'status should support skipping optional app discovery'
Assert ((@($statusSkipped.healthCriteria) -contains 'proxy_protocol') -and $statusSkipped.healthChecks.proxyProtocol -eq $false) 'proxy-only status should expose matching health criteria'
Assert ($statusSkipped.noProxyTokenCount -ge 3 -and $statusSkipped.noProxyHasLocalhost -and $statusSkipped.noProxyHasLoopbackIpv4 -and $statusSkipped.noProxyHasLoopbackIpv6) 'status should report safe NO_PROXY metadata'
$startScript = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$launcherErrorLines = @(& powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $startScript -Proxy 'http://127.0.0.1:1' -ProxyTimeoutMilliseconds 100 -NoConfig -ValidateOnly -AsJson 2>$null)
$launcherErrorExit = $LASTEXITCODE
$launcherError = ($launcherErrorLines -join "`n") | ConvertFrom-Json
Assert ($launcherErrorExit -ne 0 -and $launcherError.resultSchemaVersion -eq 1 -and $launcherError.resultType -eq 'error' -and $launcherError.errorCode -eq 'proxy_listener_invalid') 'launcher JSON errors should be structured'
$manifestScript = Join-Path $root 'scripts\New-ReleaseManifest.ps1'
$manifestJson = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $manifestScript | ConvertFrom-Json
Assert ($manifestJson.version -eq (Get-Content (Join-Path $root 'VERSION') -Raw).Trim()) 'release manifest version'
Assert (@($manifestJson.files).Count -gt 5) 'release manifest file inventory'
Assert ($manifestJson.schemaVersion -eq 2 -and $manifestJson.deterministic -and $manifestJson.fileCount -eq @($manifestJson.files).Count -and $manifestJson.contentSha256 -match '^[0-9a-f]{64}$' -and $null -eq $manifestJson.generatedAtUtc) 'deterministic release manifest metadata'
$timestampJson = @(& powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $manifestScript -IncludeGeneratedAtUtc)
$timestampManifest = ($timestampJson -join "`n") | ConvertFrom-Json
Assert (-not $timestampManifest.deterministic -and $timestampManifest.generatedAtUtc -and ($timestampJson -join "`n") -match '"generatedAtUtc"\s*:\s*"[^" ]+Z"') 'timestamped release manifest opt-in contract'
Assert (-not (@($manifestJson.files).path -contains 'launcher.local.json')) 'manifest must exclude local configuration'
Assert (-not (@($manifestJson.files).path | Where-Object { $_ -match '(^|/)output(/|$)' })) 'manifest must exclude output artifacts'
Assert (-not (@($manifestJson.files).path | Where-Object { $_ -match '^[A-Za-z]:' })) 'manifest paths must be relative'
$manifestPaths = @($manifestJson.files | ForEach-Object { [string]$_.path })
Assert (-not ($manifestPaths | Where-Object { $_ -notmatch '^[^/]+(?:/[^/]+)*$' -or $_ -match '(^|/)\.\.?(/|$)|[\r\n]|\\' })) 'manifest paths must be normalized slash-separated names'
function Get-TestManifestSortKey([string]$Value) {
    return (($Value.ToCharArray() | ForEach-Object { '{0:D5}' -f [int][char]$_ }) -join '')
}
$canonicalManifest = (($manifestJson.files | Sort-Object -Property @{ Expression = { Get-TestManifestSortKey ([string]$_.path) } } | ForEach-Object { '{0}|{1}|{2}' -f $_.path, $_.bytes, $_.sha256 }) -join "`n") + "`n"
$manifestDigest = [BitConverter]::ToString(([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($canonicalManifest)))).Replace('-', '').ToLowerInvariant()
Assert ($manifestDigest -eq $manifestJson.contentSha256) 'manifest content digest must use LF canonicalization'
$manifestPathTest = Join-Path $root 'test-release-manifest.json'
try {
    $null = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $manifestScript -OutputPath $manifestPathTest
    $manifestRerun = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $manifestScript -OutputPath $manifestPathTest | ConvertFrom-Json
    Assert (-not (@($manifestRerun.files).path -contains 'test-release-manifest.json') -and $manifestRerun.contentSha256 -eq $manifestJson.contentSha256) 'manifest must exclude its output path and remain reproducible'
} finally {
    if (Test-Path -LiteralPath $manifestPathTest) { Remove-Item -LiteralPath $manifestPathTest -Force }
}
$diagnoseScript = Join-Path $root 'scripts\diagnose.ps1'
$savedErrorActionPreference = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
try {
    $diagnoseFailure = @(& powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $diagnoseScript -EndpointUrl 'http://example.invalid/token' -AsJson 2>&1)
    $diagnoseExitCode = $LASTEXITCODE
} finally {
    $ErrorActionPreference = $savedErrorActionPreference
}
Assert ($diagnoseExitCode -ne 0 -and ($diagnoseFailure -join "`n") -match 'HTTPS') 'diagnose must reject non-HTTPS endpoints'
$diagnoseJson = & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $diagnoseScript -Proxy 'http://127.0.0.1:1' -EndpointUrl 'https://example.invalid/token' -ProxyTimeoutMilliseconds 100 -RequestTimeoutSeconds 1 -AsJson | ConvertFrom-Json
Assert ($diagnoseJson.resultSchemaVersion -eq 1 -and $diagnoseJson.resultType -eq 'diagnose' -and $diagnoseJson.proxyTimeoutMilliseconds -eq 100) 'diagnose should report the explicit proxy timeout'
Assert ($diagnoseJson.endpointScheme -eq 'https' -and $diagnoseJson.endpointHost -eq 'example.invalid' -and $diagnoseJson.endpointPort -eq 443 -and $diagnoseJson.endpointPathLength -gt 0 -and -not $diagnoseJson.endpointHasQuery -and -not $diagnoseJson.endpointHasFragment) 'diagnose endpoint metadata'

Write-Host 'All launcher tests passed.' -ForegroundColor Green
exit 0
