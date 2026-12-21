[CmdletBinding()]
param(
    [string]$Proxy = 'Auto',
    [ValidateSet('All','Environment','Windows','Clash','Listeners')] [string]$DiscoverySource = 'All',
    [string]$AppPath = '',
    [string]$ConfigPath = '',
    [string]$CompareConfigPath = '',
    [int]$ProxyTimeoutMilliseconds = 1500,
    [ValidateScript({ $_ -eq 0 -or ($_ -ge 100 -and $_ -le 120000) })] [int]$DiscoveryBudgetMilliseconds = 0,
    [ValidateRange(1, 1024)] [int]$DiscoveryMaxCandidates = 256,
    [string]$ProxyProbeTarget = 'www.googleapis.com:443',
    [string]$AdditionalNoProxy = '',
    [ValidateSet('All','Process','Windows','None')] [string]$NoProxySource = 'All',
    [string]$ChromiumBypassList = 'localhost;127.0.0.1;::1',
    [switch]$NoConfig,
    [switch]$RequireOwnerPath,
    [switch]$AllowRemoteProxy,
    [switch]$AsJson,
    [switch]$Compact,
    [switch]$Shareable,
    [switch]$IncludeDiscoveryReport,
    [switch]$ConfigOnly,
    [ValidateSet('Invalid','Warning','Change')] [string]$FailOn,
    [switch]$SkipAppCheck
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
if ($Shareable) { $AsJson = $true }
if ($AsJson -and $Compact) { throw 'Choose either -AsJson or -Compact, not both.' }

$configPathWasExplicit = $PSBoundParameters.ContainsKey('ConfigPath')
if (-not $configPathWasExplicit) { $ConfigPath = Join-Path $PSScriptRoot '..\launcher.local.json' }
if ($PSBoundParameters.ContainsKey('FailOn')) {
    if (-not $ConfigOnly) { throw 'FailOn requires -ConfigOnly.' }
    if ($FailOn -eq 'Change' -and -not $PSBoundParameters.ContainsKey('CompareConfigPath')) {
        throw 'FailOn Change requires -CompareConfigPath.'
    }
    if ($FailOn -eq 'Warning' -and $PSBoundParameters.ContainsKey('CompareConfigPath')) {
        throw 'FailOn Warning only applies to a single profile.'
    }
}
if ($PSBoundParameters.ContainsKey('CompareConfigPath') -and -not $ConfigOnly) {
    throw 'CompareConfigPath requires -ConfigOnly.'
}
if ($ConfigOnly) {
    foreach ($setting in 'NoProxySource','RequireOwnerPath','DiscoveryBudgetMilliseconds','DiscoverySource','AdditionalNoProxy','Proxy','AppPath','AllowRemoteProxy','ProxyTimeoutMilliseconds','DiscoveryMaxCandidates','ProxyProbeTarget','ChromiumBypassList','SkipAppCheck','IncludeDiscoveryReport') {
        if ($PSBoundParameters.ContainsKey($setting)) { throw "ConfigOnly checks file settings without -$setting." }
    }
    if ($NoConfig -and $configPathWasExplicit) { throw 'ConfigOnly cannot combine NoConfig with ConfigPath.' }
    $checkPath = if ($NoConfig) { '' } else { $ConfigPath }
    if ($PSBoundParameters.ContainsKey('CompareConfigPath')) {
        $comparison = Compare-LauncherConfigProfiles -Path $checkPath -Required:$configPathWasExplicit -ComparePath $CompareConfigPath
        if ($AsJson) { $comparison | ConvertTo-Json -Depth 5 }
        elseif ($Compact) {
            'valid={0}; sameSettings={1}; changed={2}; side={3}; context={4}' -f $comparison.valid,$comparison.sameSettings,($comparison.changedFields -join ','),$comparison.errorSide,$comparison.errorContext
        } else { $comparison | Format-List }
        if ($FailOn) {
            if (-not $comparison.valid) { exit 2 }
            if ($FailOn -eq 'Change' -and -not $comparison.sameSettings) { exit 4 }
            exit 0
        }
        return
    }
    $check = Get-LauncherConfigCheck -Path $checkPath -Required:$configPathWasExplicit
    if ($AsJson) { $check | ConvertTo-Json -Depth 6 }
    elseif ($Compact) { 'valid={0}; source={1}; code={2}; context={3}' -f $check.valid,$check.source,$check.errorCode,$check.errorContext }
    else { $check | Format-List }
    if ($FailOn) {
        if (-not $check.valid) { exit 2 }
        if ($FailOn -eq 'Warning' -and $check.warningCodes.Count) { exit 3 }
        exit 0
    }
    return
}
$configError = $null
$configSource = 'unavailable'
$configFields = @()
$configOverrides = @()
$resolvedConfigPath = $null
try {
    $snapshot = if ($NoConfig) { Read-LauncherConfig -Path '' -AsSnapshot }
        else { Read-LauncherConfig -Path $ConfigPath -Required:$configPathWasExplicit -AsSnapshot }
    $config = $snapshot.config
    $configSource = if ($NoConfig) { 'disabled' } else { $snapshot.source }
    $resolvedConfigPath = $snapshot.sourcePath
    $configFields = $snapshot.suppliedFields
    foreach ($key in $configFields) {
        if ($PSBoundParameters.ContainsKey($key)) { $configOverrides += $key }
    }
} catch {
    $configError = $_.Exception.Message
    $config = Read-LauncherConfig -Path ''
}
if (-not $PSBoundParameters.ContainsKey('Proxy')) { $Proxy = $config.Proxy }
if (-not $PSBoundParameters.ContainsKey('AppPath')) { $AppPath = $config.AppPath }
if (-not $PSBoundParameters.ContainsKey('ProxyTimeoutMilliseconds')) { $ProxyTimeoutMilliseconds = $config.ProxyTimeoutMilliseconds }
if (-not $PSBoundParameters.ContainsKey('ProxyProbeTarget')) { $ProxyProbeTarget = $config.ProxyProbeTarget }
if (-not $PSBoundParameters.ContainsKey('DiscoverySource')) { $DiscoverySource = $config.DiscoverySource }
else { $DiscoverySource = ConvertTo-LauncherChoice 'DiscoverySource' $DiscoverySource @('All','Environment','Windows','Clash','Listeners') }
if (-not $PSBoundParameters.ContainsKey('DiscoveryMaxCandidates')) { $DiscoveryMaxCandidates = $config.DiscoveryMaxCandidates }
if (-not $PSBoundParameters.ContainsKey('DiscoveryBudgetMilliseconds')) { $DiscoveryBudgetMilliseconds = $config.DiscoveryBudgetMilliseconds }
if (-not $PSBoundParameters.ContainsKey('NoProxySource')) { $NoProxySource = $config.NoProxySource }
else { $NoProxySource = ConvertTo-LauncherChoice 'NoProxySource' $NoProxySource @('All','Process','Windows','None') }
if (-not $PSBoundParameters.ContainsKey('AdditionalNoProxy')) { $AdditionalNoProxy = $config.AdditionalNoProxy }
if (-not $PSBoundParameters.ContainsKey('ChromiumBypassList')) { $ChromiumBypassList = $config.ChromiumBypassList }
if (-not $PSBoundParameters.ContainsKey('RequireOwnerPath')) { $RequireOwnerPath = $config.RequireOwnerPath }
if (-not $PSBoundParameters.ContainsKey('AllowRemoteProxy')) { $AllowRemoteProxy = $config.AllowRemoteProxy }
$proxyError = $null
try { $ChromiumBypassList = ConvertTo-ChromiumBypassList -Value $ChromiumBypassList }
catch {
    $proxyError = $_.Exception.Message
    $ChromiumBypassList = ''
}
try { $AdditionalNoProxy = ConvertTo-AdditionalNoProxy $AdditionalNoProxy }
catch {
    if (-not $proxyError) { $proxyError = $_.Exception.Message }
    $AdditionalNoProxy = ''
}
$noProxySummary = Get-ProcessNoProxyValue -AsSummary -NoProxySource $NoProxySource -AdditionalNoProxy $AdditionalNoProxy
$app = $null
$appError = $null
$appCheckSkipped = [bool]$SkipAppCheck
if (-not $SkipAppCheck) {
    try { $app = Find-AntigravityPath -ExplicitPath $AppPath } catch { $appError = $_.Exception.Message }
}

$candidate = $null
$validation = $null
$validationMode = $null
$validationReason = $null
$protocolCode = $null
$protocolStatus = $null
$listenerValidation = $null
$discoveryReport = $null
$selectionAttempts = 0
$candidateLimitReached = $false
$discoveryBudgetExhausted = $false
$probeTargetInput = $null
$normalizedProbeTarget = $null
# A supplied bad configuration must never silently trigger Auto discovery.
if (-not $configError -and -not $proxyError) {
    try {
        $normalizedProbeTarget = ConvertTo-ProxyProbeTarget -Target $ProxyProbeTarget
        $probeTargetInput = $ProxyProbeTarget
        $ProxyProbeTarget = $normalizedProbeTarget
        $resolution = Resolve-LocalProxy -RequireOwnerPath:$RequireOwnerPath -DiscoveryBudgetMilliseconds $DiscoveryBudgetMilliseconds -DiscoverySource $DiscoverySource -Proxy $Proxy -AllowRemoteProxy:$AllowRemoteProxy -TimeoutMilliseconds $ProxyTimeoutMilliseconds -ConnectTarget $ProxyProbeTarget -AsResult -IncludeDiscoveryReport:$IncludeDiscoveryReport -DiscoveryMaxCandidates $DiscoveryMaxCandidates
        $candidate = $resolution.Candidate
        $validation = $resolution.Validation
        $validationMode = $resolution.ValidationMode
        $proxyError = $resolution.Error
        $discoveryReport = $resolution.DiscoveryReport
        $selectionAttempts = $resolution.SelectionAttempts
        $candidateLimitReached = $resolution.CandidateLimitReached
        $discoveryBudgetExhausted = $resolution.BudgetExhausted
        if ($validationMode -eq 'protocol_only') {
            $protocolCode = $validation.Code
            $protocolStatus = $validation.StatusCode
            $validationReason = if ($validation.Ok) { 'protocol_validated' } else { 'protocol_rejected' }
        } elseif ($validation) {
            $listenerValidation = $validation
            $protocolCode = $validation.ProtocolCode
            $protocolStatus = $validation.ProtocolStatusCode
            $validationReason = $validation.Reason
        }
    } catch { $proxyError = $_.Exception.Message }
}

$processes = @(Get-Process -Name Antigravity -ErrorAction SilentlyContinue)

$healthScope = if ($SkipAppCheck) { 'proxy_only' } else { 'app_and_proxy' }
$healthCriteria = @(
    if ($configError -or $resolvedConfigPath) { 'configuration' }
    if (-not $SkipAppCheck) { 'antigravity_app' }
    'proxy_protocol'
)
$proxySources = @()
if ($candidate) { $proxySources = @($candidate.Sources) }
$healthChecks = [pscustomobject]@{
    configuration = [bool](-not $configError)
    antigravityApp = [bool]$app
    proxyProtocol = [bool]($candidate -and $validation -and $validation.Ok -and -not $proxyError)
}
$healthy = [bool]($healthChecks.configuration -and ($SkipAppCheck -or $healthChecks.antigravityApp) -and $healthChecks.proxyProtocol)
$status = [pscustomobject]@{
    resultSchemaVersion       = 1
    resultType                = 'status'
    timestampUtc             = [DateTime]::UtcNow.ToString('o')
    version                  = Get-LauncherVersion
    configPath               = if ($NoConfig) { $null } else { $ConfigPath }
    configPathResolved       = $resolvedConfigPath
    configSchemaVersion      = $config.SchemaVersion
    configSource             = $configSource
    configSuppliedFields     = $configFields
    configOverriddenFields   = $configOverrides
    configLoaded             = ($configSource -eq 'file')
    configError              = $configError
    configErrorCode           = Get-LauncherErrorCode -Message $configError
    configErrorContext       = Get-LauncherConfigurationErrorContext -Message $configError
    proxyTimeoutMilliseconds = $ProxyTimeoutMilliseconds
    discoveryBudgetMilliseconds = $DiscoveryBudgetMilliseconds
    discoveryBudgetExhausted = $discoveryBudgetExhausted
    discoverySource = $DiscoverySource
    discoveryMaxCandidates = $DiscoveryMaxCandidates
    proxyProbeTarget         = $normalizedProbeTarget
    proxyProbeTargetInput    = $probeTargetInput
    proxyProbeTargetNormalized = $normalizedProbeTarget
    appPath                  = $app
    appFound                 = [bool]$app
    appError                 = $appError
    appErrorCode             = Get-LauncherErrorCode $appError
    appCheckSkipped          = $appCheckSkipped
    proxyUrl                 = if ($candidate) { ConvertTo-ProxyEndpointDisplay -Uri $candidate.Uri } else { $null }
    proxyIdentity            = if ($candidate) { Get-ProxyCandidateIdentity -Candidate $candidate } else { $null }
    proxySource              = if ($candidate) { $candidate.Source } else { $null }
    proxySources             = $proxySources
    proxyListenerValidation  = $listenerValidation
    proxyValidationMode      = $validationMode
    proxyValidationOk        = $healthChecks.proxyProtocol
    proxyValidationReason    = $validationReason
    proxyOwnerProcessId      = if ($listenerValidation) { $listenerValidation.OwnerProcessId } else { $null }
    proxyOwnerProcessName    = if ($listenerValidation) { $listenerValidation.OwnerProcessName } else { $null }
    proxyListenerCount       = if ($listenerValidation) { $listenerValidation.ListenerCount } else { 0 }
    proxyProtocol            = if ($validation -and $protocolCode) { $validation.Protocol } else { $null }
    proxyTransportScheme     = if ($validation) { $validation.TransportScheme } else { $null }
    proxyProbe               = Get-ProxyProbeSummary $validation
    proxyProtocolCode        = $protocolCode
    proxyProtocolStatusCode  = $protocolStatus
    proxyProtocolOk          = $healthChecks.proxyProtocol
    proxyError               = $proxyError
    proxyErrorCode           = Get-LauncherErrorCode -Message $proxyError
    discoveryReport          = $discoveryReport
    selectionAttempts        = $selectionAttempts
    candidateLimitReached    = $candidateLimitReached
    antigravityProcessCount  = $processes.Count
    requireOwnerPath          = [bool]$RequireOwnerPath
    allowRemoteProxy         = [bool]$AllowRemoteProxy
    useChromiumProxy         = [bool]$config.UseChromiumProxy
    chromiumBypassList       = $ChromiumBypassList
    noProxySummary           = $noProxySummary
    noProxyTokenCount        = $noProxySummary.count
    noProxyHasLocalhost      = $noProxySummary.hasLocalhost
    noProxyHasLoopbackIpv4   = $noProxySummary.hasLoopbackIpv4
    noProxyHasLoopbackIpv6   = $noProxySummary.hasLoopbackIpv6
    healthScope              = $healthScope
    healthCriteria           = $healthCriteria
    healthChecks             = $healthChecks
    persistentProxyVariables = @('HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY') | ForEach-Object {
        [pscustomobject]@{ name = $_; userOrMachineValuePresent = [bool]([Environment]::GetEnvironmentVariable($_, 'User') -or [Environment]::GetEnvironmentVariable($_, 'Machine')) }
    }
    healthy                  = $healthy
}

if ($Shareable) {
    Get-ShareableProxyStatus $status | ConvertTo-Json -Depth 5
} elseif ($AsJson) {
    $status | ConvertTo-Json -Depth 9
} elseif ($Compact) {
    $proxyLabel = if ($candidate) { "$($candidate.Uri.Host):$($candidate.Port)" } else { '-' }
    Write-Output ("healthy={0}; appFound={1}; proxy={2}; protocol={3}; code={4}; processes={5}" -f $status.healthy, $status.appFound, $proxyLabel, $status.proxyProtocol, $status.proxyProtocolCode, $status.antigravityProcessCount)
} else {
    $status | Format-List
}
