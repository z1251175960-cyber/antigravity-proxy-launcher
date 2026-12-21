[CmdletBinding()]
param(
    [string]$Proxy = 'Auto',
    [ValidateSet('All','Environment','Windows','Clash','Listeners')] [string]$DiscoverySource = 'All',
    [string]$AppPath = '',
    [string]$Arguments = '',
    [string]$ArgumentsJson = '',
    [int]$StartupTimeoutSeconds = 20,
    [int]$ProxyTimeoutMilliseconds = 1500,
    [ValidateScript({ $_ -eq 0 -or ($_ -ge 100 -and $_ -le 120000) })] [int]$DiscoveryBudgetMilliseconds = 0,
    [ValidateRange(1,1024)] [int]$DiscoveryMaxCandidates = 256,
    [string]$ProxyProbeTarget = 'www.googleapis.com:443',
    [string]$AdditionalNoProxy = '',
    [ValidateSet('All','Process','Windows','None')] [string]$NoProxySource = 'All',
    [string]$ChromiumBypassList = 'localhost;127.0.0.1;::1',
    [string]$ConfigPath = '',
    [switch]$NoConfig,
    [switch]$ValidateOnly,
    [switch]$PlanOnly,
    [switch]$AsJson,
    [switch]$SkipWindowCheck,
    [switch]$RequireOwnerPath,
    [switch]$AllowRemoteProxy,
    [switch]$NoChromiumProxy
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')

trap {
    if ($AsJson) {
        $message = $_.Exception.Message
        $version = $null
        try { $version = Get-LauncherVersion } catch { $version = $null }
        $failure = [ordered]@{
            resultSchemaVersion = 1
            resultType = 'error'
            version = $version
            errorCode = Get-LauncherErrorCode -Message $message
            message = if ($PlanOnly) { 'Cannot build the offline launch plan.' } else { $message }
        }
        if ($PlanOnly) {
            $failure.errorContext = Get-LauncherPlanErrorContext -Message $message
            $failure.hint = Get-LauncherConfigurationHint $failure.errorContext
        }
        [pscustomobject]$failure | ConvertTo-Json -Depth 4
        exit 1
    }
    break
}

$configWasExplicit = $PSBoundParameters.ContainsKey('ConfigPath')
if (-not $configWasExplicit) { $ConfigPath = Join-Path $PSScriptRoot '..\launcher.local.json' }
$snapshot = if ($NoConfig) { Read-LauncherConfig -Path '' -AsSnapshot }
    else { Read-LauncherConfig -Path $ConfigPath -Required:$configWasExplicit -AsSnapshot }
$config = $snapshot.config
if (-not $PSBoundParameters.ContainsKey('Proxy')) { $Proxy = $config.Proxy }
if (-not $PSBoundParameters.ContainsKey('AppPath')) { $AppPath = $config.AppPath }
$hasArgumentsJson = $PSBoundParameters.ContainsKey('ArgumentsJson')
if (-not $hasArgumentsJson -and -not $PSBoundParameters.ContainsKey('Arguments')) { $Arguments = $config.Arguments }
if (-not $PSBoundParameters.ContainsKey('StartupTimeoutSeconds')) { $StartupTimeoutSeconds = $config.StartupTimeoutSeconds }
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
if (-not $PSBoundParameters.ContainsKey('SkipWindowCheck')) { $SkipWindowCheck = $config.SkipWindowCheck }
if (-not $PSBoundParameters.ContainsKey('RequireOwnerPath')) { $RequireOwnerPath = $config.RequireOwnerPath }
if (-not $PSBoundParameters.ContainsKey('AllowRemoteProxy')) { $AllowRemoteProxy = $config.AllowRemoteProxy }
$useChromiumProxy = $config.UseChromiumProxy -and -not $NoChromiumProxy

if ($hasArgumentsJson -and $PSBoundParameters.ContainsKey('Arguments')) {
    throw 'Pass either -Arguments or -ArgumentsJson, not both.'
}
# An empty array returned from an if expression becomes $null in PowerShell.
[string[]]$argumentList = @()
if ($hasArgumentsJson) {
    $argumentList = @(ConvertFrom-LauncherArgumentsJson -Json $ArgumentsJson)
} elseif (-not $PSBoundParameters.ContainsKey('Arguments') -and $null -ne $config.ArgumentList) {
    $argumentList = $config.ArgumentList
}

if ($StartupTimeoutSeconds -lt 1 -or $StartupTimeoutSeconds -gt 300) {
    throw 'StartupTimeoutSeconds must be between 1 and 300.'
}
if ($ProxyTimeoutMilliseconds -lt 100 -or $ProxyTimeoutMilliseconds -gt 10000) {
    throw 'ProxyTimeoutMilliseconds must be between 100 and 10000.'
}
$ProxyProbeTarget = ConvertTo-ProxyProbeTarget -Target $ProxyProbeTarget
$AdditionalNoProxy = ConvertTo-AdditionalNoProxy $AdditionalNoProxy
$ChromiumBypassList = ConvertTo-ChromiumBypassList -Value $ChromiumBypassList

# An offline plan resolves settings, not machines: no app lookup, listener
# inventory, bypass registry, connection attempts or process start.
if ($PlanOnly) {
    if ($ValidateOnly) { throw 'PlanOnly and ValidateOnly are mutually exclusive.' }
    if ($AppPath -and -not (Test-AntigravityExecutableName $AppPath)) {
        throw 'AppPath must be an absolute path to Antigravity.exe.'
    }
    $explicit = $Proxy -ine 'Auto'
    $server = ''
    $scheme = $null
    if ($explicit) {
        Assert-LauncherOwnerPolicy $Proxy $RequireOwnerPath $AllowRemoteProxy
        $uri = ConvertTo-ProxyUri -Proxy $Proxy -AllowRemote:$AllowRemoteProxy
        $server = ConvertTo-ProxyEndpointDisplay -Uri $uri
        $scheme = $uri.Scheme
    }
    $render = New-LauncherCommandPlan -AppPath $AppPath -ProxyUrl $server -Arguments $Arguments -ArgumentList $argumentList -UseChromiumProxy:$useChromiumProxy -ChromiumBypassList $ChromiumBypassList
    $hasList = $hasArgumentsJson -or (-not $PSBoundParameters.ContainsKey('Arguments') -and $null -ne $config.ArgumentList)
    if ($hasList) { $render.options.mode = 'list' }
    $extraRules = @(ConvertFrom-NoProxyValue @($AdditionalNoProxy))
    $local = (-not $explicit -or (Test-IsLocalProxyHost $uri.Host))
    $hasBypass = -not $PSBoundParameters.ContainsKey('ChromiumBypassList') -and $snapshot.suppliedFields -contains 'ChromiumBypassList'
    $warnings = @(Get-LauncherRoutingWarnings $render.options $local $AllowRemoteProxy $useChromiumProxy $hasBypass $extraRules)
    $preview = [pscustomobject]@{
        warningCodes = $warnings
        warningDetails = @(foreach ($code in $warnings) {
            [pscustomobject]@{ code=$code; hint=Get-LauncherWarningAdvice $code }
        })
        configSource = if ($NoConfig) { 'disabled' } else { $snapshot.source }
        resultSchemaVersion = 1
        resultType = 'launch_plan'
        version = Get-LauncherVersion
        planOnly = $true
        networkChecked = $false
        appChecked = $false
        proxySelection = if ($explicit) { 'explicit' } else { 'auto' }
        proxyTransportScheme = $scheme
        appPathConfigured = [bool]$AppPath
        chromiumProxyEnabled = [bool]$useChromiumProxy
        arguments = $render.options
        argumentSource = if ($hasArgumentsJson -or $PSBoundParameters.ContainsKey('Arguments')) { 'command_line' }
            elseif ($hasList -or $Arguments) { 'file' } else { 'defaults' }
        commandUnits = if ($render.complete) { $render.minimumUnits } else { $null }
        commandUnitsLowerBound = $render.minimumUnits
        noProxySource = $NoProxySource
        additionalNoProxyCount = $extraRules.Count
        requireOwnerPath = [bool]$RequireOwnerPath
        startupTimeoutSeconds = $StartupTimeoutSeconds
        proxyTimeoutMilliseconds = $ProxyTimeoutMilliseconds
        skipWindowCheck = [bool]$SkipWindowCheck
        discoverySource = if (-not $explicit) { $DiscoverySource } else { $null }
        discoveryMaxCandidates = if (-not $explicit) { $DiscoveryMaxCandidates } else { $null }
        discoveryBudgetMilliseconds = if (-not $explicit) { $DiscoveryBudgetMilliseconds } else { $null }
    }
    if ($AsJson) { $preview | ConvertTo-Json -Depth 5 } else { $preview | Format-List }
    return
}

# Validation-only mode is intentionally usable when Antigravity is running or
# not installed yet. It validates the network path without turning a harmless
# proxy check into an application-discovery failure. A supplied AppPath is
# still checked so typos are caught when the caller explicitly asks for it.
if ($ValidateOnly) {
    if ($AppPath) { $AppPath = Find-AntigravityPath -ExplicitPath $AppPath }
} else {
    $AppPath = Find-AntigravityPath -ExplicitPath $AppPath
    if (Get-Process -Name Antigravity -ErrorAction SilentlyContinue) {
        throw 'Antigravity is already running. Close it completely and retry. This launcher will not force-close it.'
    }
}

$resolution = Resolve-LocalProxy -RequireOwnerPath:$RequireOwnerPath -DiscoveryBudgetMilliseconds $DiscoveryBudgetMilliseconds -DiscoveryMaxCandidates $DiscoveryMaxCandidates -DiscoverySource $DiscoverySource -Proxy $Proxy -AllowRemoteProxy:$AllowRemoteProxy -TimeoutMilliseconds $ProxyTimeoutMilliseconds -ConnectTarget $ProxyProbeTarget -AsResult
if ($resolution.Error) { throw $resolution.Error }
$candidate = $resolution.Candidate
$proxyUrl = ConvertTo-ProxyEndpointDisplay -Uri $candidate.Uri
$proxyValidation = $resolution.Validation
$validationOutput = New-LauncherResult -Version (Get-LauncherVersion) -ProxyUrl $proxyUrl -ProxySource $candidate.Source -ProxySources $candidate.Sources -ProxyPort $candidate.Port -ProxyTransportScheme $candidate.Uri.Scheme -ProxyIdentity (Get-ProxyCandidateIdentity -Candidate $candidate) -ProxySourceCount @($candidate.Sources).Count -ProxyValidation $proxyValidation -ValidateOnly:$ValidateOnly -ChromiumProxyEnabled:$useChromiumProxy -ProxyProbeTarget $ProxyProbeTarget -AppPath $AppPath
$validationOutput.proxyValidationMode = $resolution.ValidationMode
$validationOutput | Add-Member -NotePropertyName noProxySource -NotePropertyValue $NoProxySource
$validationOutput | Add-Member -NotePropertyName additionalNoProxyCount -NotePropertyValue @(ConvertFrom-NoProxyValue @($AdditionalNoProxy)).Count
if (-not $AsJson) {
    Write-Output "PROXY_URL=$proxyUrl"
    Write-Output "PROXY_SOURCE=$($candidate.Source); PORT=$($candidate.Port)"
}

if ($ValidateOnly) {
    if ($AsJson) { $validationOutput | ConvertTo-Json -Depth 4 }
    return
}

$started = Start-AntigravityWithProxy -AppPath $AppPath -ProxyUrl $proxyUrl -Arguments $Arguments -ArgumentList $argumentList -ChromiumBypassList $ChromiumBypassList -UseChromiumProxy:$useChromiumProxy -NoProxySource $NoProxySource -AdditionalNoProxy $AdditionalNoProxy
try {
    $observation = Wait-AntigravityStartup -Started $started -TimeoutSeconds $StartupTimeoutSeconds -SkipWindowCheck:$SkipWindowCheck
    $startedId = $observation.processId
    if ($AsJson) {
        $validationOutput.validateOnly = $false
        $validationOutput.pid = $startedId
        $validationOutput.startup = $observation
        $validationOutput | ConvertTo-Json -Depth 4
    } else {
        Write-Output "ANTIGRAVITY_PID=$startedId; PROCESS_ONLY_PROXY=$proxyUrl"
    }
} finally {
    $started.Dispose()
}
