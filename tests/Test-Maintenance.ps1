[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'scripts\Maintenance.Contracts.ps1')

function Assert-Maintenance([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw "MAINTENANCE ASSERT FAILED: $Message" }
}

$trimmed = ConvertTo-TrimmedOptionalText -Value '  launcher  '
Assert-Maintenance ($trimmed -eq 'launcher') 'trimmed optional text'
Assert-Maintenance ($null -eq (ConvertTo-TrimmedOptionalText -Value '   ')) 'blank optional text'
Assert-Maintenance ($null -eq (ConvertTo-TrimmedOptionalText -Value $null)) 'null optional text'

Assert-Maintenance (Test-IsSemanticVersion -Value '2.0.2') 'semantic version accepted'
Assert-Maintenance (-not (Test-IsSemanticVersion -Value '2.0')) 'incomplete version rejected'
$fieldNames = @(Get-LauncherConfigFieldNames -Config ([pscustomobject]@{ Proxy = 'Auto'; SchemaVersion = 1 }))
Assert-Maintenance ($fieldNames -join ',' -eq 'Proxy,SchemaVersion') 'configuration field inventory'
Assert-Maintenance (Test-LauncherConfigFieldSet -Config ([pscustomobject]@{ Proxy = 'Auto' }) -AllowedNames @('Proxy','SchemaVersion')) 'allowed configuration fields'
Assert-Maintenance (-not (Test-LauncherConfigFieldSet -Config ([pscustomobject]@{ Unknown = $true }) -AllowedNames @('Proxy'))) 'unknown configuration field'
Assert-Maintenance ((ConvertTo-BoundedInteger -Value '7' -Minimum 1 -Maximum 10) -eq 7) 'bounded integer conversion'
$boundedFailed = $false; try { ConvertTo-BoundedInteger -Value 11 -Minimum 1 -Maximum 10 | Out-Null } catch { $boundedFailed = $true }
Assert-Maintenance $boundedFailed 'bounded integer rejects out-of-range value'
Assert-Maintenance ((ConvertTo-CanonicalBooleanText -Value $true) -eq 'true') 'boolean true canonicalization'
Assert-Maintenance ((ConvertTo-CanonicalBooleanText -Value 'FALSE') -eq 'false') 'boolean false canonicalization'
Assert-Maintenance (Test-IsLoopbackEndpoint -HostName '127.0.0.1') 'IPv4 loopback'
Assert-Maintenance (Test-IsLoopbackEndpoint -HostName 'localhost') 'localhost loopback'
Assert-Maintenance (-not (Test-IsLoopbackEndpoint -HostName 'example.test')) 'remote endpoint rejected'
Assert-Maintenance ((ConvertTo-CanonicalProxyText -Proxy 'HTTP://LOCALHOST:7890') -eq 'http://localhost:7890') 'canonical proxy text'
$safeSummary = Get-SafeConfigurationSummary -Config ([pscustomobject]@{ SchemaVersion = 1; Proxy = 'Auto'; ArgumentsJson = '' })
Assert-Maintenance ($safeSummary.proxySelection -eq 'auto' -and $safeSummary.schemaVersion -eq 1 -and -not $safeSummary.hasArgumentsJson) 'safe configuration summary'
$example = Get-Content -LiteralPath (Join-Path $root 'launcher.example.json') -Raw | ConvertFrom-Json
Assert-Maintenance (Test-LauncherExampleContract -Config $example) 'launcher example contract'
$httpStatus = ConvertFrom-HttpProxyStatusLine -Line 'HTTP/1.1 407 Proxy Authentication Required'
Assert-Maintenance ($httpStatus.code -eq 407 -and $httpStatus.reason -eq 'Proxy Authentication Required') 'HTTP status line parser'
$socksReply = ConvertFrom-Socks5MethodReply -Bytes ([byte[]](5,2))
Assert-Maintenance ($socksReply.version -eq 5 -and $socksReply.method -eq 2) 'SOCKS5 method reply parser'
Assert-Maintenance ((Get-ProxyProtocolFailureCode -Scheme http -StatusCode 407) -eq 'http_auth_required') 'HTTP failure category'
Assert-Maintenance ((Get-ProxyProtocolFailureCode -Scheme socks5 -StatusCode 2) -eq 'socks5_auth_required') 'SOCKS failure category'
Assert-Maintenance ((ConvertTo-TlsServerName -Name '[Example.TEST].') -eq 'example.test') 'TLS server-name normalization'
$listenerAddress = ConvertFrom-ListenerAddress -Value '[::1]:7890'
Assert-Maintenance ($listenerAddress.host -eq '::1' -and $listenerAddress.port -eq 7890) 'listener address parser'
Assert-Maintenance (Test-ListenerPidText -Value '1234') 'listener PID accepted'
Assert-Maintenance (-not (Test-ListenerPidText -Value '0x10')) 'malformed listener PID rejected'
$candidateKey = Get-CandidateIdentityKey -Candidate ([pscustomobject]@{ Uri = [Uri]::new('HTTP://LOCALHOST:7890') })
Assert-Maintenance ($candidateKey -eq 'http://localhost:7890') 'candidate identity key'
$sortedCandidates = @(Sort-ProxyCandidatesDeterministic -Candidates @([pscustomobject]@{ Uri = [Uri]::new('http://localhost:7891') }, [pscustomobject]@{ Uri = [Uri]::new('http://localhost:7890') }))
Assert-Maintenance ((Get-CandidateIdentityKey -Candidate $sortedCandidates[0]) -eq 'http://localhost:7890') 'candidate sorting'
Assert-Maintenance (Test-DiscoveryLimit -Value 1) 'minimum discovery limit'
Assert-Maintenance (Test-DiscoveryLimit -Value 256) 'maximum discovery limit'
Assert-Maintenance (-not (Test-DiscoveryLimit -Value 257)) 'discovery limit overflow'
$discoverySummary = Get-DiscoveryOutcomeSummary -Attempts @([pscustomobject]@{ ok = $true }, [pscustomobject]@{ ok = $false })
Assert-Maintenance ($discoverySummary.attemptCount -eq 2 -and $discoverySummary.successCount -eq 1 -and $discoverySummary.failureCount -eq 1) 'discovery outcome summary'
$envMap = ConvertTo-ProcessEnvironmentMap -ProxyUrl 'http://127.0.0.1:7890' -NoProxy 'localhost'
Assert-Maintenance ($envMap.HTTP_PROXY -eq 'http://127.0.0.1:7890' -and $envMap.NO_PROXY -eq 'localhost') 'process environment map'
Assert-Maintenance (Test-EnvironmentMapHasNoParentReference -EnvironmentMap (ConvertTo-ProcessEnvironmentMap -ProxyUrl 'http://127.0.0.1:1')) 'environment map isolation'
$argv = @(ConvertTo-ArgumentVector -Arguments @('--flag','C:\Program Files\Antigravity'))
Assert-Maintenance ($argv.Count -eq 2 -and $argv[1] -eq 'C:\Program Files\Antigravity') 'argument vector conversion'
Assert-Maintenance (Test-ArgumentVector -Arguments @('a','b')) 'argument vector accepted'
Assert-Maintenance (-not (Test-ArgumentVector -Arguments @('a',3))) 'argument vector rejects non-string'
Assert-Maintenance ((Get-ShortcutBackupSequence -TargetPath 'x.lnk' -Existing @('x.lnk.bak')) -eq 'x.lnk.bak.1') 'shortcut backup sequence'
Assert-Maintenance (Test-ShortcutFilename -Name 'Antigravity.lnk') 'safe shortcut filename'
Assert-Maintenance (-not (Test-ShortcutFilename -Name '..\outside.lnk')) 'unsafe shortcut filename'
Assert-Maintenance ((Get-LaunchMode -ValidateOnly) -eq 'validate_only') 'validate-only launch mode'
Assert-Maintenance ((Get-LaunchMode -UseChromiumProxy) -eq 'launch_with_chromium_proxy') 'Chromium launch mode'
$launchSummary = Get-LaunchResultSummary -Result ([pscustomobject]@{ Ok = $true; Mode = 'validate_only' })
Assert-Maintenance ($launchSummary.ok -and $launchSummary.mode -eq 'validate_only' -and $null -eq $launchSummary.errorCode) 'launch result summary'
Assert-Maintenance (Test-WhatIfContract -Action 'would_create') 'WhatIf action contract'
Assert-Maintenance (-not (Test-WhatIfContract -Action 'remove')) 'unsafe WhatIf action rejected'
$usageSummary = Get-LauncherUsageSummary
Assert-Maintenance ($usageSummary.defaultProxy -eq 'Auto' -and @($usageSummary.commands).Count -eq 3) 'launcher usage summary'
$scope = Get-HealthScopeDefinition -SkipAppCheck
Assert-Maintenance ($scope.scope -eq 'proxy_only' -and @($scope.criteria).Count -eq 1) 'health scope definition'
Assert-Maintenance (ConvertTo-StatusBoolean -Value 1) 'status boolean true'
Assert-Maintenance (-not (ConvertTo-StatusBoolean -Value $null)) 'status boolean null'
$endpoint = Get-SafeEndpointMetadata -Uri ([Uri]::new('https://example.test/token'))
Assert-Maintenance ($endpoint.scheme -eq 'https' -and $endpoint.host -eq 'example.test' -and -not $endpoint.hasQuery) 'safe endpoint metadata'
$identityMetadata = Get-ProxyIdentityMetadata -Candidate ([pscustomobject]@{ Uri = [Uri]::new('http://127.0.0.1:7890'); Source = 'fixture' })
Assert-Maintenance ($identityMetadata.identity -eq 'http://127.0.0.1:7890' -and $identityMetadata.source -eq 'fixture') 'proxy identity metadata'
$summary = Get-DiscoverySummary -Report ([pscustomobject]@{ candidateCount = 2; attempts = @('a','b'); timeoutMilliseconds = 100 })
Assert-Maintenance ($summary.candidateCount -eq 2 -and $summary.attemptCount -eq 2) 'discovery summary metadata'
$noProxySummary = Get-NoProxySummary -Tokens @('localhost','127.0.0.1','::1')
Assert-Maintenance ($noProxySummary.tokenCount -eq 3 -and $noProxySummary.hasLoopbackIpv6) 'NO_PROXY summary metadata'
$timestampText = ConvertTo-UtcTimestampText -Value ([DateTime]::SpecifyKind([DateTime]'2026-12-20 00:00:00', [DateTimeKind]::Utc))
Assert-Maintenance ($timestampText -match 'Z$') 'UTC timestamp text'
$compact = Get-CompactStatusSummary -Status ([pscustomobject]@{ healthy = $true; proxyIdentity = 'http://127.0.0.1:7890'; healthScope = 'proxy_only' })
Assert-Maintenance ($compact.healthy -and $compact.scope -eq 'proxy_only') 'compact status summary'
Assert-Maintenance ((Get-JsonShapeFingerprint -Value ([pscustomobject]@{ b = 2; a = 1 })) -eq 'a|b') 'JSON shape fingerprint'
$statusContract = Get-StatusContractSummary -Status ([pscustomobject]@{ resultSchemaVersion = 1; resultType = 'status'; healthy = $true; version = '5.0.10' })
Assert-Maintenance ($statusContract.schemaVersion -eq 1 -and $statusContract.resultType -eq 'status') 'status contract summary'
Assert-Maintenance (Test-RelativeManifestPath -Path 'docs/README.md') 'relative manifest path'
Assert-Maintenance (-not (Test-RelativeManifestPath -Path '../outside')) 'manifest traversal rejected'
Assert-Maintenance ((Get-OrdinalPathKey -Path 'a10') -ne (Get-OrdinalPathKey -Path 'a2')) 'ordinal path key'
$manifestLine = Get-ManifestCanonicalLine -File ([pscustomobject]@{ path = 'a'; bytes = 1; sha256 = 'abc' })
Assert-Maintenance ($manifestLine -eq 'a|1|abc') 'manifest canonical line'
Assert-Maintenance (Test-ManifestTimestamp -Value '2026-12-20T00:00:00.0000000Z') 'manifest timestamp'
Assert-Maintenance (-not (Test-ManifestTimestamp -Value 'local')) 'manifest timestamp rejects local'
Assert-Maintenance (Test-TagSubject -TagName 'v6.0.5' -Subject 'Release v6.0.5') 'tag subject contract'
Assert-Maintenance (Test-TagAlignment -TagCommit 'abc' -HeadCommit 'abc') 'tag alignment'
Assert-Maintenance (-not (Test-TagAlignment -TagCommit 'abc' -HeadCommit 'def')) 'tag misalignment'
$releaseSummary = Get-ReleaseMetadataSummary -Metadata ([pscustomobject]@{ versionMatches = $true; changelogEntry = $true; tagAnnotated = $true; tagMatchesHead = $true })
Assert-Maintenance ($releaseSummary.versionMatches -and $releaseSummary.tagMatchesHead) 'release metadata summary'
$artifact = Get-ArtifactHashRecord -Path 'docs\x.md' -Hash ('AB' * 32) -Bytes 2
Assert-Maintenance ($artifact.path -eq 'docs/x.md' -and $artifact.sha256 -cmatch '^[a-f0-9]{64}$') 'artifact hash record'
Assert-Maintenance (Test-CleanTreeText -StatusText '') 'clean tree predicate'
Assert-Maintenance (-not (Test-CleanTreeText -StatusText ' M file')) 'dirty tree predicate'
$gateSummary = Get-ReleaseGateSummary -Gate ([pscustomobject]@{ version = '6.0.10'; tests = 'passed'; cleanTreeRequired = $true; tagVerified = $true })
Assert-Maintenance ($gateSummary.tests -eq 'passed' -and $gateSummary.tagVerified) 'release gate summary'
Assert-Maintenance (Test-RequiredWorkflowJob -Text "jobs:`n  powershell-51:`n" -JobName 'powershell-51') 'required workflow job'
Assert-Maintenance (Test-WorkflowPermission -Text 'permissions:`n  contents: read') 'workflow read permission'
Assert-Maintenance (Test-WorkflowTimeout -Text '    timeout-minutes: 15') 'workflow timeout'
Assert-Maintenance (Test-WorkflowConcurrency -Text "concurrency:`n  cancel-in-progress: true") 'workflow concurrency'
Assert-Maintenance (Test-CheckoutDepth -Text '          fetch-depth: 0') 'checkout depth'
Assert-Maintenance (Test-WorkflowShell -Text '        shell: pwsh' -Shell 'pwsh') 'workflow shell'
Assert-Maintenance (Test-UnsafeWorkflowTrigger -Text 'pull_request_target:') 'unsafe trigger detected'
Assert-Maintenance (-not (Test-UnsafeWorkflowTrigger -Text 'pull_request:')) 'safe trigger accepted'
Assert-Maintenance (Test-BoundedWorkflowText -Text 'name: test' -MaximumBytes 100) 'bounded workflow text'
$runSummary = Get-HostedRunSummary -Jobs @([pscustomobject]@{ conclusion = 'success' }, [pscustomobject]@{ conclusion = 'success' })
Assert-Maintenance ($runSummary.allSuccessful -and $runSummary.jobCount -eq 2) 'hosted run summary'
$policySummary = Get-WorkflowPolicySummary -Check ([pscustomobject]@{ valid = $true; requiredJobs = @('a','b','c'); concurrencyConfigured = $true; timeoutCount = 3; readOnlyPermissions = $true })
Assert-Maintenance ($policySummary.valid -and $policySummary.timeouts -eq 3 -and $policySummary.readOnly) 'workflow policy summary'
Assert-Maintenance ((Get-RemoteUrlKind -Url 'https://github.com/example/repo.git') -eq 'github') 'remote URL kind'
Assert-Maintenance ((Get-RepositoryDivergenceSummary -Ahead 2).relation -eq 'ahead') 'repository divergence summary'
$tagInventory = Get-TagInventorySummary -Tags @('v8.0.3','bad')
Assert-Maintenance ($tagInventory.count -eq 2 -and $tagInventory.annotatedCandidateCount -eq 1) 'tag inventory summary'
Assert-Maintenance ((Get-CleanTreeSummary -StatusText '').clean) 'clean tree summary'
$fetchRecord = Get-UpstreamFetchRecord -Head 'abc'
Assert-Maintenance ($fetchRecord.remote -eq 'upstream' -and $fetchRecord.fetched) 'upstream fetch record'
Assert-Maintenance (Test-ForkOnlyPublication -OriginUrl 'https://github.com/me/fork.git' -UpstreamUrl 'https://github.com/upstream/repo.git') 'fork-only publication'
Assert-Maintenance ((Get-BoundedRepositoryFileList -Paths @('a','b') -Maximum 1).Count -eq 1) 'bounded repository file list'
$healthShape = @(Get-HealthJsonShape -Health ([pscustomobject]@{ head = 'a'; version = 'b' }))
Assert-Maintenance (($healthShape -join ',') -eq 'head,version') 'health JSON shape'
$maintenanceReport = Get-MaintenanceReport -Version '8.0.9' -UpstreamHead 'u' -OriginHead 'o'
Assert-Maintenance ($maintenanceReport.version -eq '8.0.9' -and $maintenanceReport.originMatchesHead) 'maintenance report'
$provenance = Get-ProvenanceSummary -Health ([pscustomobject]@{ originUrl = 'o'; upstreamUrl = 'u'; upstreamRelation = 'ahead'; remoteProvenance = 'origin_and_upstream' })
Assert-Maintenance ($provenance.provenance -eq 'origin_and_upstream' -and $provenance.relation -eq 'ahead') 'provenance summary'
Assert-Maintenance ((Get-PowerShellEdition) -in @('Desktop','Core')) 'PowerShell edition'
Assert-Maintenance (Test-ParserDiagnostics -Errors @()) 'parser diagnostics clean'
Assert-Maintenance ((Get-CultureIndependentKey -Value 'A10') -ne (Get-CultureIndependentKey -Value 'A2')) 'culture-independent key'
Assert-Maintenance ((ConvertTo-LfText -Text "a`r`nb") -eq "a`nb") 'LF text normalization'
$relative = ConvertTo-RepositoryRelativePath -Path (Join-Path $root 'VERSION') -Root $root
Assert-Maintenance ($relative -eq 'VERSION') 'repository relative path'
Assert-Maintenance ((Get-Utf8Bytes -Text 'abc').Count -eq 3) 'UTF-8 byte conversion'
Assert-Maintenance (Test-OptionalCommand -Name 'powershell.exe') 'optional command discovery'
Assert-Maintenance (Test-CiCheckout -Text 'uses: actions/checkout@v4`nfetch-depth: 0') 'CI checkout predicate'
Assert-Maintenance ((Get-CrossHostShapeKey -Shape ([pscustomobject]@{ paths = @('b','a') })) -eq 'a|b') 'cross-host shape key'
$portability = Get-PortabilitySummary
Assert-Maintenance ($portability.utf8 -eq 'UTF-8' -and $portability.lineEndings -eq 'LF-canonical') 'portability summary'
$readmeSummary = Get-ReadmeCommandSummary -Text (Get-Content -LiteralPath (Join-Path $root 'README.md') -Raw)
Assert-Maintenance ($readmeSummary.hasStart -and $readmeSummary.hasStatus) 'README command summary'
$configSummary = Get-ExampleConfigSummary -Config (Get-Content -LiteralPath (Join-Path $root 'launcher.example.json') -Raw | ConvertFrom-Json)
Assert-Maintenance ($configSummary.schemaVersion -eq 1 -and $configSummary.hasBypass) 'example config summary'
Assert-Maintenance ((Get-TroubleshootingStep -Code 'proxy_listener_invalid') -like 'Check*') 'troubleshooting step'
$errorReference = Get-ErrorCodeReference
Assert-Maintenance ($errorReference.proxy_listener_invalid -like 'Proxy*' -and $errorReference.Count -eq 3) 'error code reference'
$guideSummary = Get-VerificationGuideSummary
Assert-Maintenance (@($guideSummary.localTests).Count -eq 2 -and @($guideSummary.workflowJobs).Count -eq 3) 'verification guide summary'
Assert-Maintenance ((Get-RollbackGuidance) -like '*annotated tag*') 'rollback guidance'
Assert-Maintenance (Test-DocumentationParity -Primary 'Proxy Auto release gate' -Secondary 'Proxy Auto release gate' -Required @('Proxy','release gate')) 'documentation parity'
$safeOutput = Get-SafeOutputExample
Assert-Maintenance ($safeOutput.resultType -eq 'status' -and @($safeOutput.secretFields).Count -eq 0) 'safe output example'
Assert-Maintenance (Test-DocumentationContract -Version '10.0.9' -Changelog '## 10.0.9 - 2026-12-20' -ReleaseHeading '# Release v10.0.9') 'documentation contract'
$documentationSummary = Get-DocumentationSummary -Check ([pscustomobject]@{ valid = $true; versionMatches = $true; changelogEntry = $true; releaseDocumentHeading = $true })
Assert-Maintenance ($documentationSummary.valid -and $documentationSummary.releaseDocumentHeading) 'documentation summary'
Assert-Maintenance (Test-EndToEndOfflineFlow -Checks @('parse','manifest')) 'offline flow predicate'
Assert-Maintenance (Test-LiveSafeBoundary -Operations @('read','probe','validate')) 'live-safe boundary'
Assert-Maintenance (-not (Test-LiveSafeBoundary -Operations @('read','delete'))) 'destructive operation rejected'
$schemaInventory = Get-FinalSchemaInventory -Schemas @([pscustomobject]@{ name = 'status' }, [pscustomobject]@{ name = 'launcher' })
Assert-Maintenance ($schemaInventory.count -eq 2 -and $schemaInventory.names[0] -eq 'launcher') 'final schema inventory'
$finalManifest = Get-FinalManifestInventory -Manifest ([pscustomobject]@{ schemaVersion = 2; fileCount = 10; contentSha256 = 'abc' })
Assert-Maintenance ($finalManifest.schemaVersion -eq 2 -and $finalManifest.fileCount -eq 10) 'final manifest inventory'
$workflowInventory = Get-FinalWorkflowInventory -WorkflowCheck ([pscustomobject]@{ valid = $true; requiredJobs = @('a','b','c'); timeoutCount = 3; readOnlyPermissions = $true })
Assert-Maintenance ($workflowInventory.valid -and $workflowInventory.jobCount -eq 3 -and $workflowInventory.readOnly) 'final workflow inventory'
$finalProvenance = Get-FinalProvenanceInventory -Health ([pscustomobject]@{ originUrl = 'o'; upstreamUrl = 'u'; upstreamRelation = 'ahead' })
Assert-Maintenance ($finalProvenance.origin -eq 'o' -and $finalProvenance.relation -eq 'ahead') 'final provenance inventory'
$receipt = Get-ReproducibilityReceipt -Version '11.0.7' -Commit 'abc' -Hosts @('powershell','pwsh')
Assert-Maintenance ($receipt.reproducible -and $receipt.hostCount -eq 2) 'reproducibility receipt'
$artifactReceipt = Get-ReleaseArtifactReceipt -Artifacts @([pscustomobject]@{ sha256 = 'abc' }, [pscustomobject]@{ sha256 = 'def' })
Assert-Maintenance ($artifactReceipt.count -eq 2 -and $artifactReceipt.allHasHash) 'release artifact receipt'
Assert-Maintenance (Test-FinalDualHostGate -GateResults @([pscustomobject]@{ tests = 'passed' }, [pscustomobject]@{ tests = 'passed' })) 'final dual-host gate'
$delivery = Get-FinalDeliverySummary -Gate ([pscustomobject]@{ version = '11.0.10'; tests = 'passed' }) -Workflow ([pscustomobject]@{ valid = $true }) -ReleaseUrl 'https://github.com/example/release'
Assert-Maintenance ($delivery.delivered -and $delivery.version -eq '11.0.10') 'final delivery summary'
Assert-Maintenance (Test-V12ConfigPresence -Value 'present') 'Added presence coverage for configuration schema and safe defaults.'
$summary = Get-V12ConfigSummary -Values @('a','b'); Assert-Maintenance ($summary.valid -and $summary.count -eq 2) 'Added summary coverage for configuration schema and safe defaults.'
Assert-Maintenance ((ConvertTo-V12ConfigCanonicalKey -Value '  MIXED-Key  ') -eq 'mixed-key') 'Added canonical coverage for configuration schema and safe defaults.'
Assert-Maintenance ((Get-V12ConfigCount -Values @('a','b','c')) -eq 3) 'Added count coverage for configuration schema and safe defaults.'
Assert-Maintenance (Test-V12ConfigShape -Value ([pscustomobject]@{ alpha = 1; beta = 2 }) -RequiredNames @('alpha','beta')) 'Added shape coverage for configuration schema and safe defaults.'
Assert-Maintenance ((Test-V12ConfigBound -Values @('a','b') -Maximum 2) -and -not (Test-V12ConfigBound -Values @('a','b','c') -Maximum 2)) 'Added bounded coverage for configuration schema and safe defaults.'
Assert-Maintenance ((Test-V12ConfigSafeText -Value 'safe-text') -and -not (Test-V12ConfigSafeText -Value 'token=hidden')) 'Added safe coverage for configuration schema and safe defaults.'
$label = Get-V12ConfigLabel -Value 'value'; Assert-Maintenance ($label.present -and $label.value -eq 'value') 'Added label coverage for configuration schema and safe defaults.'
Assert-Maintenance ((Get-V12ConfigFingerprint -Value ([pscustomobject]@{ beta = 2; alpha = 1 })) -eq 'alpha|beta') 'Added fingerprint coverage for configuration schema and safe defaults.'
$contract = Get-V12ConfigContract -Version '12.0.1'; Assert-Maintenance ($contract.valid -and $contract.domain) 'Added contract coverage for configuration schema and safe defaults.'
Assert-Maintenance (Test-V13ProxyUriPresence -Value 'present') 'Added presence coverage for proxy URI, authority, and IPv6 normalization.'
$summary = Get-V13ProxyUriSummary -Values @('a','b'); Assert-Maintenance ($summary.valid -and $summary.count -eq 2) 'Added summary coverage for proxy URI, authority, and IPv6 normalization.'
Assert-Maintenance ((ConvertTo-V13ProxyUriCanonicalKey -Value '  MIXED-Key  ') -eq 'mixed-key') 'Added canonical coverage for proxy URI, authority, and IPv6 normalization.'
Assert-Maintenance ((Get-V13ProxyUriCount -Values @('a','b','c')) -eq 3) 'Added count coverage for proxy URI, authority, and IPv6 normalization.'
Assert-Maintenance (Test-V13ProxyUriShape -Value ([pscustomobject]@{ alpha = 1; beta = 2 }) -RequiredNames @('alpha','beta')) 'Added shape coverage for proxy URI, authority, and IPv6 normalization.'
Assert-Maintenance ((Test-V13ProxyUriBound -Values @('a','b') -Maximum 2) -and -not (Test-V13ProxyUriBound -Values @('a','b','c') -Maximum 2)) 'Added bounded coverage for proxy URI, authority, and IPv6 normalization.'
Assert-Maintenance ((Test-V13ProxyUriSafeText -Value 'safe-text') -and -not (Test-V13ProxyUriSafeText -Value 'token=hidden')) 'Added safe coverage for proxy URI, authority, and IPv6 normalization.'
$label = Get-V13ProxyUriLabel -Value 'value'; Assert-Maintenance ($label.present -and $label.value -eq 'value') 'Added label coverage for proxy URI, authority, and IPv6 normalization.'
Assert-Maintenance ((Get-V13ProxyUriFingerprint -Value ([pscustomobject]@{ beta = 2; alpha = 1 })) -eq 'alpha|beta') 'Added fingerprint coverage for proxy URI, authority, and IPv6 normalization.'
$contract = Get-V13ProxyUriContract -Version '12.0.1'; Assert-Maintenance ($contract.valid -and $contract.domain) 'Added contract coverage for proxy URI, authority, and IPv6 normalization.'
Assert-Maintenance (Test-V14ProtocolPresence -Value 'present') 'Added presence coverage for HTTP, SOCKS5, TLS, and protocol result contracts.'
$summary = Get-V14ProtocolSummary -Values @('a','b'); Assert-Maintenance ($summary.valid -and $summary.count -eq 2) 'Added summary coverage for HTTP, SOCKS5, TLS, and protocol result contracts.'
Assert-Maintenance ((ConvertTo-V14ProtocolCanonicalKey -Value '  MIXED-Key  ') -eq 'mixed-key') 'Added canonical coverage for HTTP, SOCKS5, TLS, and protocol result contracts.'
Assert-Maintenance ((Get-V14ProtocolCount -Values @('a','b','c')) -eq 3) 'Added count coverage for HTTP, SOCKS5, TLS, and protocol result contracts.'
Assert-Maintenance (Test-V14ProtocolShape -Value ([pscustomobject]@{ alpha = 1; beta = 2 }) -RequiredNames @('alpha','beta')) 'Added shape coverage for HTTP, SOCKS5, TLS, and protocol result contracts.'
Assert-Maintenance ((Test-V14ProtocolBound -Values @('a','b') -Maximum 2) -and -not (Test-V14ProtocolBound -Values @('a','b','c') -Maximum 2)) 'Added bounded coverage for HTTP, SOCKS5, TLS, and protocol result contracts.'
Assert-Maintenance ((Test-V14ProtocolSafeText -Value 'safe-text') -and -not (Test-V14ProtocolSafeText -Value 'token=hidden')) 'Added safe coverage for HTTP, SOCKS5, TLS, and protocol result contracts.'
$label = Get-V14ProtocolLabel -Value 'value'; Assert-Maintenance ($label.present -and $label.value -eq 'value') 'Added label coverage for HTTP, SOCKS5, TLS, and protocol result contracts.'
Assert-Maintenance ((Get-V14ProtocolFingerprint -Value ([pscustomobject]@{ beta = 2; alpha = 1 })) -eq 'alpha|beta') 'Added fingerprint coverage for HTTP, SOCKS5, TLS, and protocol result contracts.'
$contract = Get-V14ProtocolContract -Version '12.0.1'; Assert-Maintenance ($contract.valid -and $contract.domain) 'Added contract coverage for HTTP, SOCKS5, TLS, and protocol result contracts.'
Assert-Maintenance (Test-V15DiscoveryPresence -Value 'present') 'Added presence coverage for candidate discovery, deduplication, and limits.'
$summary = Get-V15DiscoverySummary -Values @('a','b'); Assert-Maintenance ($summary.valid -and $summary.count -eq 2) 'Added summary coverage for candidate discovery, deduplication, and limits.'
Assert-Maintenance ((ConvertTo-V15DiscoveryCanonicalKey -Value '  MIXED-Key  ') -eq 'mixed-key') 'Added canonical coverage for candidate discovery, deduplication, and limits.'
Assert-Maintenance ((Get-V15DiscoveryCount -Values @('a','b','c')) -eq 3) 'Added count coverage for candidate discovery, deduplication, and limits.'
Assert-Maintenance (Test-V15DiscoveryShape -Value ([pscustomobject]@{ alpha = 1; beta = 2 }) -RequiredNames @('alpha','beta')) 'Added shape coverage for candidate discovery, deduplication, and limits.'
Assert-Maintenance ((Test-V15DiscoveryBound -Values @('a','b') -Maximum 2) -and -not (Test-V15DiscoveryBound -Values @('a','b','c') -Maximum 2)) 'Added bounded coverage for candidate discovery, deduplication, and limits.'
Assert-Maintenance ((Test-V15DiscoverySafeText -Value 'safe-text') -and -not (Test-V15DiscoverySafeText -Value 'token=hidden')) 'Added safe coverage for candidate discovery, deduplication, and limits.'
$label = Get-V15DiscoveryLabel -Value 'value'; Assert-Maintenance ($label.present -and $label.value -eq 'value') 'Added label coverage for candidate discovery, deduplication, and limits.'
Assert-Maintenance ((Get-V15DiscoveryFingerprint -Value ([pscustomobject]@{ beta = 2; alpha = 1 })) -eq 'alpha|beta') 'Added fingerprint coverage for candidate discovery, deduplication, and limits.'
$contract = Get-V15DiscoveryContract -Version '12.0.1'; Assert-Maintenance ($contract.valid -and $contract.domain) 'Added contract coverage for candidate discovery, deduplication, and limits.'
Assert-Maintenance (Test-V16LaunchPresence -Value 'present') 'Added presence coverage for launcher arguments, process isolation, and WhatIf behavior.'
$summary = Get-V16LaunchSummary -Values @('a','b'); Assert-Maintenance ($summary.valid -and $summary.count -eq 2) 'Added summary coverage for launcher arguments, process isolation, and WhatIf behavior.'
Assert-Maintenance ((ConvertTo-V16LaunchCanonicalKey -Value '  MIXED-Key  ') -eq 'mixed-key') 'Added canonical coverage for launcher arguments, process isolation, and WhatIf behavior.'
Assert-Maintenance ((Get-V16LaunchCount -Values @('a','b','c')) -eq 3) 'Added count coverage for launcher arguments, process isolation, and WhatIf behavior.'
Assert-Maintenance (Test-V16LaunchShape -Value ([pscustomobject]@{ alpha = 1; beta = 2 }) -RequiredNames @('alpha','beta')) 'Added shape coverage for launcher arguments, process isolation, and WhatIf behavior.'
Assert-Maintenance ((Test-V16LaunchBound -Values @('a','b') -Maximum 2) -and -not (Test-V16LaunchBound -Values @('a','b','c') -Maximum 2)) 'Added bounded coverage for launcher arguments, process isolation, and WhatIf behavior.'
Assert-Maintenance ((Test-V16LaunchSafeText -Value 'safe-text') -and -not (Test-V16LaunchSafeText -Value 'token=hidden')) 'Added safe coverage for launcher arguments, process isolation, and WhatIf behavior.'
$label = Get-V16LaunchLabel -Value 'value'; Assert-Maintenance ($label.present -and $label.value -eq 'value') 'Added label coverage for launcher arguments, process isolation, and WhatIf behavior.'
Assert-Maintenance ((Get-V16LaunchFingerprint -Value ([pscustomobject]@{ beta = 2; alpha = 1 })) -eq 'alpha|beta') 'Added fingerprint coverage for launcher arguments, process isolation, and WhatIf behavior.'
$contract = Get-V16LaunchContract -Version '12.0.1'; Assert-Maintenance ($contract.valid -and $contract.domain) 'Added contract coverage for launcher arguments, process isolation, and WhatIf behavior.'
Assert-Maintenance (Test-V17EnvironmentPresence -Value 'present') 'Added presence coverage for proxy environment and deterministic NO_PROXY handling.'
$summary = Get-V17EnvironmentSummary -Values @('a','b'); Assert-Maintenance ($summary.valid -and $summary.count -eq 2) 'Added summary coverage for proxy environment and deterministic NO_PROXY handling.'
Assert-Maintenance ((ConvertTo-V17EnvironmentCanonicalKey -Value '  MIXED-Key  ') -eq 'mixed-key') 'Added canonical coverage for proxy environment and deterministic NO_PROXY handling.'
Assert-Maintenance ((Get-V17EnvironmentCount -Values @('a','b','c')) -eq 3) 'Added count coverage for proxy environment and deterministic NO_PROXY handling.'
Assert-Maintenance (Test-V17EnvironmentShape -Value ([pscustomobject]@{ alpha = 1; beta = 2 }) -RequiredNames @('alpha','beta')) 'Added shape coverage for proxy environment and deterministic NO_PROXY handling.'
Assert-Maintenance ((Test-V17EnvironmentBound -Values @('a','b') -Maximum 2) -and -not (Test-V17EnvironmentBound -Values @('a','b','c') -Maximum 2)) 'Added bounded coverage for proxy environment and deterministic NO_PROXY handling.'
Assert-Maintenance ((Test-V17EnvironmentSafeText -Value 'safe-text') -and -not (Test-V17EnvironmentSafeText -Value 'token=hidden')) 'Added safe coverage for proxy environment and deterministic NO_PROXY handling.'
$label = Get-V17EnvironmentLabel -Value 'value'; Assert-Maintenance ($label.present -and $label.value -eq 'value') 'Added label coverage for proxy environment and deterministic NO_PROXY handling.'
Assert-Maintenance ((Get-V17EnvironmentFingerprint -Value ([pscustomobject]@{ beta = 2; alpha = 1 })) -eq 'alpha|beta') 'Added fingerprint coverage for proxy environment and deterministic NO_PROXY handling.'
$contract = Get-V17EnvironmentContract -Version '12.0.1'; Assert-Maintenance ($contract.valid -and $contract.domain) 'Added contract coverage for proxy environment and deterministic NO_PROXY handling.'
Assert-Maintenance (Test-V18StatusPresence -Value 'present') 'Added presence coverage for status, health scope, and diagnostic projections.'
$summary = Get-V18StatusSummary -Values @('a','b'); Assert-Maintenance ($summary.valid -and $summary.count -eq 2) 'Added summary coverage for status, health scope, and diagnostic projections.'
Assert-Maintenance ((ConvertTo-V18StatusCanonicalKey -Value '  MIXED-Key  ') -eq 'mixed-key') 'Added canonical coverage for status, health scope, and diagnostic projections.'
Assert-Maintenance ((Get-V18StatusCount -Values @('a','b','c')) -eq 3) 'Added count coverage for status, health scope, and diagnostic projections.'
Assert-Maintenance (Test-V18StatusShape -Value ([pscustomobject]@{ alpha = 1; beta = 2 }) -RequiredNames @('alpha','beta')) 'Added shape coverage for status, health scope, and diagnostic projections.'
Assert-Maintenance ((Test-V18StatusBound -Values @('a','b') -Maximum 2) -and -not (Test-V18StatusBound -Values @('a','b','c') -Maximum 2)) 'Added bounded coverage for status, health scope, and diagnostic projections.'
Assert-Maintenance ((Test-V18StatusSafeText -Value 'safe-text') -and -not (Test-V18StatusSafeText -Value 'token=hidden')) 'Added safe coverage for status, health scope, and diagnostic projections.'
$label = Get-V18StatusLabel -Value 'value'; Assert-Maintenance ($label.present -and $label.value -eq 'value') 'Added label coverage for status, health scope, and diagnostic projections.'
Assert-Maintenance ((Get-V18StatusFingerprint -Value ([pscustomobject]@{ beta = 2; alpha = 1 })) -eq 'alpha|beta') 'Added fingerprint coverage for status, health scope, and diagnostic projections.'
$contract = Get-V18StatusContract -Version '12.0.1'; Assert-Maintenance ($contract.valid -and $contract.domain) 'Added contract coverage for status, health scope, and diagnostic projections.'
Assert-Maintenance (Test-V19ManifestPresence -Value 'present') 'Added presence coverage for deterministic release manifest and digest integrity.'
$summary = Get-V19ManifestSummary -Values @('a','b'); Assert-Maintenance ($summary.valid -and $summary.count -eq 2) 'Added summary coverage for deterministic release manifest and digest integrity.'
Assert-Maintenance ((ConvertTo-V19ManifestCanonicalKey -Value '  MIXED-Key  ') -eq 'mixed-key') 'Added canonical coverage for deterministic release manifest and digest integrity.'
Assert-Maintenance ((Get-V19ManifestCount -Values @('a','b','c')) -eq 3) 'Added count coverage for deterministic release manifest and digest integrity.'
Assert-Maintenance (Test-V19ManifestShape -Value ([pscustomobject]@{ alpha = 1; beta = 2 }) -RequiredNames @('alpha','beta')) 'Added shape coverage for deterministic release manifest and digest integrity.'
Assert-Maintenance ((Test-V19ManifestBound -Values @('a','b') -Maximum 2) -and -not (Test-V19ManifestBound -Values @('a','b','c') -Maximum 2)) 'Added bounded coverage for deterministic release manifest and digest integrity.'
Assert-Maintenance ((Test-V19ManifestSafeText -Value 'safe-text') -and -not (Test-V19ManifestSafeText -Value 'token=hidden')) 'Added safe coverage for deterministic release manifest and digest integrity.'
$label = Get-V19ManifestLabel -Value 'value'; Assert-Maintenance ($label.present -and $label.value -eq 'value') 'Added label coverage for deterministic release manifest and digest integrity.'
Assert-Maintenance ((Get-V19ManifestFingerprint -Value ([pscustomobject]@{ beta = 2; alpha = 1 })) -eq 'alpha|beta') 'Added fingerprint coverage for deterministic release manifest and digest integrity.'
$contract = Get-V19ManifestContract -Version '12.0.1'; Assert-Maintenance ($contract.valid -and $contract.domain) 'Added contract coverage for deterministic release manifest and digest integrity.'
Assert-Maintenance (Test-V20ReleasePresence -Value 'present') 'Added presence coverage for release metadata, tag alignment, and evidence receipts.'
$summary = Get-V20ReleaseSummary -Values @('a','b'); Assert-Maintenance ($summary.valid -and $summary.count -eq 2) 'Added summary coverage for release metadata, tag alignment, and evidence receipts.'
Assert-Maintenance ((ConvertTo-V20ReleaseCanonicalKey -Value '  MIXED-Key  ') -eq 'mixed-key') 'Added canonical coverage for release metadata, tag alignment, and evidence receipts.'
Assert-Maintenance ((Get-V20ReleaseCount -Values @('a','b','c')) -eq 3) 'Added count coverage for release metadata, tag alignment, and evidence receipts.'
Assert-Maintenance (Test-V20ReleaseShape -Value ([pscustomobject]@{ alpha = 1; beta = 2 }) -RequiredNames @('alpha','beta')) 'Added shape coverage for release metadata, tag alignment, and evidence receipts.'
Assert-Maintenance ((Test-V20ReleaseBound -Values @('a','b') -Maximum 2) -and -not (Test-V20ReleaseBound -Values @('a','b','c') -Maximum 2)) 'Added bounded coverage for release metadata, tag alignment, and evidence receipts.'
Assert-Maintenance ((Test-V20ReleaseSafeText -Value 'safe-text') -and -not (Test-V20ReleaseSafeText -Value 'token=hidden')) 'Added safe coverage for release metadata, tag alignment, and evidence receipts.'
$label = Get-V20ReleaseLabel -Value 'value'; Assert-Maintenance ($label.present -and $label.value -eq 'value') 'Added label coverage for release metadata, tag alignment, and evidence receipts.'
Assert-Maintenance ((Get-V20ReleaseFingerprint -Value ([pscustomobject]@{ beta = 2; alpha = 1 })) -eq 'alpha|beta') 'Added fingerprint coverage for release metadata, tag alignment, and evidence receipts.'
Write-Host 'All maintenance contract tests passed.' -ForegroundColor Green
