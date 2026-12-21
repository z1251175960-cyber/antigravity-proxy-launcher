Set-StrictMode -Version Latest

$script:ProxyProcessNamePattern = '^(verge-mihomo|mihomo|mihomo-windows.*|clash|clash-meta|clash-verge|xray|xray-windows.*|v2ray|sing-box|v2rayN)$'

function Test-IsLocalProxyHost {
    param([Parameter(Mandatory)] [string]$HostName)
    $normalized = $HostName.Trim()
    if ($normalized -ieq 'localhost') { return $true }
    $address = $null
    if ($normalized -match '^\[(?<ipv6>[^\[\]]+)\]$') { $normalized = $Matches.ipv6 }
    if ([Net.IPAddress]::TryParse($normalized, [ref]$address)) {
        return [Net.IPAddress]::IsLoopback($address)
    }
    return $false
}

function ConvertFrom-LauncherFileBytes {
    param([byte[]]$Data)
    $encoding = [Text.UTF8Encoding]::new($false, $true)
    $skip = 0
    $length = $Data.Length
    if ($length -ge 4 -and $Data[0] -eq 255 -and $Data[1] -eq 254 -and $Data[2] -eq 0 -and $Data[3] -eq 0) {
        $encoding = [Text.UTF32Encoding]::new($false, $true, $true)
        $skip = 4
    } elseif ($length -ge 4 -and $Data[0] -eq 0 -and $Data[1] -eq 0 -and $Data[2] -eq 254 -and $Data[3] -eq 255) {
        $encoding = [Text.UTF32Encoding]::new($true, $true, $true)
        $skip = 4
    } elseif ($length -ge 2 -and $Data[0] -eq 255 -and $Data[1] -eq 254) {
        $encoding = [Text.UnicodeEncoding]::new($false, $true, $true)
        $skip = 2
    } elseif ($length -ge 2 -and $Data[0] -eq 254 -and $Data[1] -eq 255) {
        $encoding = [Text.UnicodeEncoding]::new($true, $true, $true)
        $skip = 2
    } elseif ($length -ge 3 -and $Data[0] -eq 239 -and $Data[1] -eq 187 -and $Data[2] -eq 191) {
        $skip = 3
    }
    try { return $encoding.GetString($Data, $skip, $length - $skip) }
    catch { throw 'Text file contains invalid Unicode.' }
}

function Read-BoundedTextFile {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$Path,
        [ValidateRange(1024, 16777216)] [int]$MaxBytes = 1048576,
        [ValidateRange(0, 5)] [int]$RetryCount = 3,
        [ValidateRange(0, 1000)] [int]$RetryDelayMilliseconds = 50,
        [AllowEmptyString()] [string]$ExpectedSha256
    )

    try {
        $item = Get-Item -LiteralPath $Path -Force -ErrorAction Stop
        if ($item -isnot [IO.FileInfo]) { throw 'not a file' }
    } catch { throw 'Text file: cannot read input.' }
    $limitError = "Text file exceeds the $MaxBytes-byte safety limit."
    for ($attempt = 0; $attempt -le $RetryCount; $attempt++) {
        $stream = $null
        try {
            $stream = [IO.File]::Open($item.FullName, 'Open', 'Read', 'Read')
            if ($stream.Length -gt $MaxBytes) { throw $limitError }
            $bytes = [byte[]]::new([int]$stream.Length)
            $offset = 0
            while ($offset -lt $bytes.Length) {
                $read = $stream.Read($bytes, $offset, $bytes.Length - $offset)
                if (-not $read) { throw 'File changed during read.' }
                $offset += $read
            }
            if ($stream.ReadByte() -ne -1) { throw 'File changed during read.' }
            break
        } catch {
            if ($_.Exception.Message -ceq $limitError) { throw }
            if ($attempt -ge $RetryCount) { throw 'Text file: cannot read input.' }
        } finally {
            if ($stream) { $stream.Dispose() }
        }
        Start-Sleep -Milliseconds $RetryDelayMilliseconds
    }
    if ($PSBoundParameters.ContainsKey('ExpectedSha256')) {
        if ($ExpectedSha256 -cnotmatch '\A[A-Fa-f0-9]{64}\z') { throw 'ExpectedSha256 must contain exactly 64 hex digits.' }
        # Hash precisely the buffer we decode, including its original BOM and
        # line endings. No second path lookup between verification and use.
        $digest = [Security.Cryptography.SHA256]::Create()
        try { $hex = [BitConverter]::ToString($digest.ComputeHash($bytes)).Replace('-', '') }
        finally { $digest.Dispose() }
        if ($hex -ine $ExpectedSha256) { throw 'Input SHA-256 mismatch.' }
    }
    return ConvertFrom-LauncherFileBytes -Data $bytes
}
function Get-LauncherVersion {
    [CmdletBinding()]
    param([string]$Root = (Split-Path $PSScriptRoot -Parent))

    $versionPath = Join-Path $Root 'VERSION'
    try { $item = Get-Item -LiteralPath $versionPath -Force -ErrorAction Stop }
    catch { throw 'Cannot read VERSION file.' }
    if ($item -isnot [IO.FileInfo] -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw 'VERSION must be a regular file.'
    }
    $version = (Read-BoundedTextFile -Path $versionPath -MaxBytes 1024 -RetryCount 1).Trim()
    if ($version -cnotmatch '\A[0-9]+\.[0-9]+\.[0-9]+\z') {
        throw 'VERSION is not a three-part ASCII version.'
    }
    return $version
}

function ConvertTo-ChromiumBypassList {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [AllowEmptyString()] [string]$Value)

    if ($Value.Length -gt 32767) { throw 'ChromiumBypassList exceeds the Windows command line limit.' }
    if ([string]::IsNullOrWhiteSpace($Value) -or $Value -match '["\x00-\x1f\x7f-\x9f\u2028\u2029]') {
        throw 'ChromiumBypassList must be non-empty and must not contain quotes, control characters or line separators.'
    }
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $normalized = New-Object 'System.Collections.Generic.List[string]'
    foreach ($item in ($Value -split '[;,]')) {
        $token = $item.Trim()
        if ($token -and $seen.Add($token)) { [void]$normalized.Add($token) }
    }
    if ($normalized.Count -eq 0) { throw 'ChromiumBypassList must contain at least one token.' }
    return ($normalized -join ';')
}

function ConvertTo-ProxyEndpointDisplay {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [Uri]$Uri)

    $displayHost = $Uri.Host.Trim('[', ']')
    if ($displayHost -match ':') {
        $address = $null
        if ([Net.IPAddress]::TryParse($displayHost, [ref]$address)) { $displayHost = $address.ToString() }
        $displayHost = "[$displayHost]"
    }
    return '{0}://{1}:{2}' -f $Uri.Scheme, $displayHost, $Uri.Port
}

function Get-ShareableProxyStatus {
    param([Parameter(Mandatory)]$Status)
    $report = $Status.discoveryReport
    $coverage = $null
    if ($report -and $report.PSObject.Properties['stopReason']) {
        $coverage = [pscustomobject]@{
            stopReason = $report.stopReason
            discovered = $report.discoveredCandidateCount
            attempted = $report.candidateCount
            accepted = $report.acceptedCount
            omitted = $report.unattemptedCount
        }
    }
    [pscustomobject]@{
        resultSchemaVersion = 1
        resultType = 'status_summary'
        version = $Status.version
        healthy = $Status.healthy
        healthScope = $Status.healthScope
        configurationValid = $Status.healthChecks.configuration
        configErrorCode = $Status.configErrorCode
        configErrorContext = $Status.configErrorContext
        appCheckSkipped = $Status.appCheckSkipped
        appFound = $Status.appFound
        appErrorCode = $Status.appErrorCode
        proxyErrorCode = $Status.proxyErrorCode
        proxyValidationMode = $Status.proxyValidationMode
        proxyValidationReason = $Status.proxyValidationReason
        proxyTransportScheme = $Status.proxyTransportScheme
        proxyProtocolCode = $Status.proxyProtocolCode
        proxyProtocolStatus = $Status.proxyProtocolStatusCode
        probeScope = if ($Status.proxyProbe) { $Status.proxyProbe.scope } else { $null }
        selectionAttempts = $Status.selectionAttempts
        candidateLimitReached = $Status.candidateLimitReached
        discoveryBudgetExhausted = $Status.discoveryBudgetExhausted
        discovery = $coverage
        noProxySource = $Status.noProxySummary.source
        noProxyWithinLimit = $Status.noProxySummary.withinLimit
        noProxyHasWildcard = $Status.noProxySummary.hasWildcard
    }
}

function Get-LauncherErrorCode {
    [CmdletBinding()]
    param([AllowEmptyString()] [string]$Message = '')

    if ([string]::IsNullOrWhiteSpace($Message)) { return $null }
    if ($Message -match '^(?:Remote )?Proxy protocol validation failed \[(?<code>[a-z0-9_]+)\]') {
        switch ($Matches.code) {
            'tcp_connect_failed' { return 'proxy_tcp_connect_failed' }
            'tls_handshake_failed' { return 'proxy_tls_failed' }
            'probe_timeout' { return 'proxy_timeout' }
            'http_auth_required' { return 'proxy_auth_required' }
            'socks5_auth_required' { return 'proxy_auth_required' }
            default { return 'proxy_protocol_invalid' }
        }
    }
    switch -Regex ($Message) {
        '^Antigravity\.exe not found' { return 'app_not_found' }
        '^AppPath must' { return 'app_path_invalid' }
        '^Antigravity is already running' { return 'app_already_running' }
        '^Antigravity startup observation failed' { return 'app_observation_failed' }
        '^Antigravity exited during startup' { return 'app_exited' }
        '^Antigravity did not create a visible window' { return 'app_window_timeout' }
        '^Merged NO_PROXY' { return 'no_proxy_too_long' }
        '^PlanOnly and ValidateOnly' { return 'mode_conflict' }
        '^RequireOwnerPath' { return 'owner_policy_conflict' }
        '^Discovery budget exhausted' { return 'discovery_budget_exhausted' }
        '^DiscoveryMaxCandidates reached' { return 'discovery_limit_reached' }
        '^No verified local proxy listener found' { return 'proxy_not_found' }
        '^Proxy listener is not reachable|^Proxy listener validation failed' { return 'proxy_listener_invalid' }
        '^(Invalid|Unknown|Unsupported) launcher configuration|^Launcher configuration|^Configuration field' { return 'configuration_invalid' }
        '^ArgumentsJson|^Arguments must|^Pass either -?Arguments' { return 'arguments_invalid' }
        '^Proxy URL|^Invalid proxy URL|^Unsupported proxy scheme|^Proxy credentials|^Only a local proxy' { return 'proxy_url_invalid' }
        'ProxyProbeTarget' { return 'probe_target_invalid' }
        'ChromiumBypassList' { return 'bypass_list_invalid' }
        '^(Proxy|Startup)?Timeout(Milliseconds|Seconds) must' { return 'timeout_invalid' }
        'http_auth_required|socks5_auth_required|requires credentials' { return 'proxy_auth_required' }
        '^(tls_handshake_failed|TLS handshake|SSL\b|certificate\b)' { return 'proxy_tls_failed' }
        '^(probe_timeout|Proxy probe timed out|timed out|timeout\b)' { return 'proxy_timeout' }
        'tcp_connect_failed|TCP connect failed' { return 'proxy_tcp_connect_failed' }
        '^(Remote )?Proxy protocol validation failed' { return 'proxy_protocol_invalid' }
        default { return 'launcher_error' }
    }
}

function Get-LauncherConfigurationErrorContext {
    [CmdletBinding()]
    param([AllowEmptyString()] [string]$Message = '')

    if ([string]::IsNullOrWhiteSpace($Message)) { return $null }
    switch -Regex ($Message) {
        '^RequireOwnerPath' { return 'owner_policy' }
        '^Launcher configuration must be a file' { return 'not_a_file' }
        '^Launcher configuration must be a JSON object' { return 'expected_object' }
        '^Invalid launcher configuration: malformed JSON' { return 'invalid_json' }
        '^Invalid launcher configuration: invalid Unicode' { return 'invalid_encoding' }
        '^Invalid launcher configuration: file exceeds' { return 'size_limit' }
        '^Invalid launcher configuration: cannot (inspect|read)' { return 'read_failed' }
        '^Configuration field conflict' { return 'argument_conflict' }
        '^Configuration field StartupTimeoutSeconds must be between' { return 'startup_timeout_range' }
        '^Configuration field ProxyTimeoutMilliseconds must be between' { return 'proxy_timeout_range' }
        '^Configuration field SchemaVersion' { return 'schema_type' }
        '^Launcher configuration not found' { return 'missing_configuration' }
        '^Invalid launcher configuration: duplicate field' { return 'duplicate_field' }
        '(?i)unknown launcher configuration field' { return 'unknown_field' }
        '(?i)schema version' { return 'schema_version' }
        '(?i)ProxyProbeTarget' { return 'probe_target' }
        '(?i)ChromiumBypassList' { return 'bypass_list' }
        '(?i)Proxy URL|proxy scheme|proxy credentials|field Proxy\b|^Only a local proxy' { return 'proxy_value' }
        '^Configuration field DiscoverySource' { return 'discovery_source' }
        '^Configuration field DiscoveryMaxCandidates' { return 'discovery_limit' }
        '^Configuration field DiscoveryBudgetMilliseconds' { return 'discovery_budget' }
        '^Configuration field NoProxySource' { return 'no_proxy_source' }
        '^Configuration field AdditionalNoProxy' { return 'additional_no_proxy' }
        '(?i)Configuration field' { return 'field_type_or_range' }
        '(?i)empty' { return 'empty_configuration' }
        default { return 'configuration_parse_error' }
    }
}

function Assert-ProxyTimeoutMilliseconds {
    [CmdletBinding()]
    param([int]$TimeoutMilliseconds = 1500)

    if ($TimeoutMilliseconds -lt 100 -or $TimeoutMilliseconds -gt 10000) {
        throw 'TimeoutMilliseconds must be between 100 and 10000.'
    }
    return $TimeoutMilliseconds
}

function New-LauncherResult {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$Version,
        [Parameter(Mandatory)] [string]$ProxyUrl,
        [Parameter(Mandatory)] [string]$ProxySource,
        [Parameter(Mandatory)] [int]$ProxyPort,
        [string]$ProxyTransportScheme = '',
        [string]$ProxyIdentity = '',
        [int]$ProxySourceCount = 0,
        [pscustomobject]$ProxyValidation = $null,
        [bool]$ValidateOnly = $true,
        [bool]$ChromiumProxyEnabled = $true,
        [AllowEmptyCollection()] [string[]]$ProxySources = @(),
        [string]$ProxyProbeTarget = 'www.googleapis.com:443',
        [string]$AppPath = ''
    )

    [ordered]@{
        resultSchemaVersion = 1
        resultType = 'launcher'
        version = $Version
        proxyUrl = $ProxyUrl
        proxySource = $ProxySource
        proxySources = @($ProxySources)
        proxyPort = $ProxyPort
        proxyTransportScheme = if ($ProxyTransportScheme) { $ProxyTransportScheme } else { $null }
        proxyIdentity = if ($ProxyIdentity) { $ProxyIdentity } else { $null }
        proxySourceCount = $ProxySourceCount
        proxyValidation = $ProxyValidation
        proxyProbe = Get-ProxyProbeSummary $ProxyValidation
        proxyEnvironmentVariables = @('HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY', 'http_proxy', 'https_proxy', 'all_proxy', 'NO_PROXY', 'no_proxy')
        validateOnly = $ValidateOnly
        chromiumProxyEnabled = $ChromiumProxyEnabled
        proxyProbeTarget = $ProxyProbeTarget
        appPath = if ($AppPath) { $AppPath } else { $null }
    }
}

function Test-AntigravityExecutableName {
    param([string]$Path)
    if (-not $Path -or $Path.Length -gt 32767 -or $Path -match '[\x00-\x1f\x7f"<>|?*]') { return $false }
    $normal = $Path.Replace('/','\')
    if ($normal -notmatch '^(?:[a-z]:\\|\\\\[^\\:]+\\[^\\:]+\\)(?:[^\\:]+\\)*Antigravity\.exe\z') { return $false }
    foreach ($part in ($normal -split '\\')) {
        if ($part -and ($part.EndsWith('.') -or $part.EndsWith(' '))) { return $false }
    }
    return $true
}

function Get-AntigravityRegistryPaths {
    foreach ($keyPath in @(
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths\Antigravity.exe',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\App Paths\Antigravity.exe',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\App Paths\Antigravity.exe'
    )) {
        try {
            $key = Get-Item -LiteralPath $keyPath -ErrorAction Stop
            $value = $key.GetValue('')
            if ($value -isnot [string]) { continue }
            $candidate = $value.Trim()
            if ($candidate.Length -gt 1 -and $candidate.StartsWith('"') -and $candidate.EndsWith('"')) {
                $candidate = $candidate.Substring(1,$candidate.Length-2)
            }
            # App Paths must point at an executable, not a command line.
            if ($candidate -match '^[a-z]:[\\/]' -and (Test-AntigravityExecutableName $candidate)) { $candidate }
        } catch { Write-Verbose 'An App Paths record was unavailable.' }
    }
}

function Get-AntigravityInstallCandidates {
    param([string]$LocalRoot = $env:LOCALAPPDATA, [string]$ProgramRoot = $env:ProgramFiles,
          [string]$ProgramRootX86 = ${env:ProgramFiles(x86)}, [switch]$SkipRegistry)
    $locations = @(
        if ($LocalRoot) {
            foreach ($name in 'Antigravity','Antigravity IDE','antigravity-ide') {
                [IO.Path]::Combine($LocalRoot,'Programs',$name,'Antigravity.exe')
            }
        }
        foreach ($base in $ProgramRoot,$ProgramRootX86) {
            if ($base) { [IO.Path]::Combine($base,'Antigravity','Antigravity.exe') }
        }
        if (-not $SkipRegistry) { Get-AntigravityRegistryPaths }
    )
    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($location in $locations) {
        $path = $location.Replace('/','\')
        if ((Test-AntigravityExecutableName $path) -and $seen.Add($path)) { $path }
    }
}

function Find-AntigravityPath {
    [CmdletBinding()]
    param([string]$ExplicitPath = '')

    if ($ExplicitPath) {
        if (-not (Test-AntigravityExecutableName $ExplicitPath)) {
            throw 'AppPath must be an absolute path to Antigravity.exe.'
        }
        try {
            $file = Get-Item -LiteralPath $ExplicitPath -Force -ErrorAction Stop
            if ($file -is [IO.FileInfo] -and $file.Name -ieq 'Antigravity.exe') { return $file.FullName }
        } catch { Write-Verbose 'Explicit executable lookup failed.' }
        throw 'Antigravity.exe not found at the supplied AppPath.'
    }
    foreach ($candidate in (Get-AntigravityInstallCandidates)) {
        if (-not (Test-AntigravityExecutableName $candidate)) { continue }
        try { return Find-AntigravityPath -ExplicitPath $candidate }
        catch { continue }
    }
    throw 'Antigravity.exe not found. Pass -AppPath with an absolute path.'
}

function ConvertFrom-LauncherSettingsJson {
    param([string]$Text)
    $offset = 0
    $fields = [ordered]@{}
    $duplicate = 'Invalid launcher configuration: duplicate field.'
    try {
        if ((Read-LauncherJsonToken $Text ([ref]$offset)) -ne '{') { throw 'object' }
        $key = Read-LauncherJsonToken $Text ([ref]$offset)
        if ($key -ne '}') {
            while ($true) {
                $name = ConvertFrom-LauncherJsonString $key
                if ($fields.Contains($name)) { throw $duplicate }
                if ((Read-LauncherJsonToken $Text ([ref]$offset)) -ne ':') { throw 'colon' }
                $value = Read-LauncherJsonToken $Text ([ref]$offset)
                if ($name -ieq 'ArgumentList') {
                    if ($value -ne '[') { throw 'string array' }
                    $fields[$name] = Read-LauncherStringArray $Text ([ref]$offset)
                } elseif ($value.StartsWith('"')) { $fields[$name] = ConvertFrom-LauncherJsonString $value }
                elseif ($value -ceq 'true') { $fields[$name] = $true }
                elseif ($value -ceq 'false') { $fields[$name] = $false }
                elseif ($value -ceq 'null') { $fields[$name] = $null }
                elseif ($value -match '^-?[0-9]+$') {
                    $fields[$name] = [long]::Parse($value, [Globalization.CultureInfo]::InvariantCulture)
                } else { throw 'scalar' }
                $next = Read-LauncherJsonToken $Text ([ref]$offset)
                if ($next -eq '}') { break }
                if ($next -ne ',') { throw 'comma' }
                $key = Read-LauncherJsonToken $Text ([ref]$offset)
            }
        }
        if ($offset -ne $Text.Length) { throw 'trailing data' }
    } catch {
        if ($_.Exception.Message -ceq $duplicate) { throw $duplicate }
        throw 'Invalid launcher configuration: malformed JSON.'
    }
    return $fields
}

function ConvertTo-LauncherChoice {
    param([string]$Field, $Value, [string[]]$Choices)
    if ($Value -is [string]) {
        foreach ($choice in $Choices) {
            if ([StringComparer]::OrdinalIgnoreCase.Equals($choice,$Value)) { return $choice }
        }
    }
    throw "Configuration field $Field must be one of: $($Choices -join ', ')."
}

function Read-LauncherConfig {
    [CmdletBinding()]
    param([string]$Path, [switch]$Required, [switch]$AsSnapshot)

    $defaults = [ordered]@{
        SchemaVersion         = 1
        Proxy                = 'Auto'
        AppPath              = ''
        Arguments            = ''
        ArgumentList         = $null
        AdditionalNoProxy    = ''
        NoProxySource        = 'All'
        DiscoverySource      = 'All'
        DiscoveryMaxCandidates = 256
        DiscoveryBudgetMilliseconds = 0
        StartupTimeoutSeconds = 20
        ProxyTimeoutMilliseconds = 1500
        ProxyProbeTarget     = 'www.googleapis.com:443'
        SkipWindowCheck      = $false
        AllowRemoteProxy     = $false
        RequireOwnerPath     = $false
        UseChromiumProxy     = $true
        ChromiumBypassList   = 'localhost;127.0.0.1;::1'
    }
    $item = $null
    if ($Path) {
        try { $item = Get-Item -LiteralPath $Path -Force -ErrorAction Stop }
        catch [System.Management.Automation.ItemNotFoundException] { $item = $null }
        catch { throw 'Invalid launcher configuration: cannot inspect file.' }
    }
    if ($null -eq $item) {
        if ($Required) { throw 'Launcher configuration not found.' }
        if ($AsSnapshot) {
            return [pscustomobject]@{ config = [pscustomobject]$defaults; source = 'defaults'; sourcePath = $null; suppliedFields = @() }
        }
        return [pscustomobject]$defaults
    }
    if ($item -isnot [IO.FileInfo]) { throw 'Launcher configuration must be a file.' }
    try { $raw = Read-BoundedTextFile -Path $Path }
    catch {
        if ($_.Exception.Message -match 'invalid Unicode') { throw 'Invalid launcher configuration: invalid Unicode.' }
        if ($_.Exception.Message -match '^Text file exceeds') { throw 'Invalid launcher configuration: file exceeds size limit.' }
        throw 'Invalid launcher configuration: cannot read file.'
    }
    if ([string]::IsNullOrWhiteSpace($raw)) { throw 'Launcher configuration is empty.' }
    if (-not $raw.TrimStart().StartsWith('{')) { throw 'Launcher configuration must be a JSON object.' }
    $inputConfig = ConvertFrom-LauncherSettingsJson $raw
    foreach ($field in $inputConfig.psbase.Keys) {
        if (-not $defaults.Contains($field)) { throw 'Unknown launcher configuration field.' }
    }
    # OrderedDictionary can replace the original key spelling on assignment.
    foreach ($key in @($defaults.psbase.Keys)) {
        if ($inputConfig.Contains($key)) { $defaults[$key] = $inputConfig[$key] }
    }
    if ($defaults.SchemaVersion -isnot [int] -and $defaults.SchemaVersion -isnot [long]) {
        throw 'Configuration field SchemaVersion must be an integer.'
    }
    if ($defaults.SchemaVersion -ne 1) {
        throw "Unsupported launcher configuration schema version '$($defaults.SchemaVersion)'."
    }
    if ($defaults.Proxy -isnot [string] -or [string]::IsNullOrWhiteSpace($defaults.Proxy)) {
        throw 'Configuration field Proxy must be a non-empty string.'
    }
    if ($defaults.Proxy -ne 'Auto') {
        # Validate syntax only; the effective CLI/config policy is enforced
        # during resolution after command-line overrides are known.
        $null = ConvertTo-ProxyUri -Proxy $defaults.Proxy -AllowRemote
    }
    foreach ($name in 'AppPath', 'Arguments') {
        if ($defaults[$name] -isnot [string] -or $defaults[$name].IndexOf([char]0) -ge 0) { throw "Configuration field $name must be a string without NUL characters." }
    }
    if ($null -ne $defaults.ArgumentList) {
        if ($defaults.Arguments) { throw 'Configuration field conflict: specify either Arguments or ArgumentList.' }
        foreach ($arg in $defaults.ArgumentList) {
            if ($arg.IndexOf([char]0) -ge 0) { throw 'Configuration field ArgumentList must not contain NUL.' }
        }
    }
    if ($defaults.AdditionalNoProxy -isnot [string]) { throw 'Configuration field AdditionalNoProxy must be a string.' }
    $defaults.AdditionalNoProxy = ConvertTo-AdditionalNoProxy $defaults.AdditionalNoProxy
    $defaults.NoProxySource = ConvertTo-LauncherChoice 'NoProxySource' $defaults.NoProxySource @('All','Process','Windows','None')
    $defaults.DiscoverySource = ConvertTo-LauncherChoice 'DiscoverySource' $defaults.DiscoverySource @('All','Environment','Windows','Clash','Listeners')
    $limit = $defaults.DiscoveryMaxCandidates
    if (($limit -isnot [int] -and $limit -isnot [long]) -or $limit -lt 1 -or $limit -gt 1024) {
        throw 'Configuration field DiscoveryMaxCandidates must be an integer between 1 and 1024.'
    }
    $budget = $defaults.DiscoveryBudgetMilliseconds
    if (($budget -isnot [int] -and $budget -isnot [long]) -or ($budget -ne 0 -and ($budget -lt 100 -or $budget -gt 120000))) {
        throw 'Configuration field DiscoveryBudgetMilliseconds must be 0 or an integer between 100 and 120000.'
    }
    if ($defaults.ChromiumBypassList -isnot [string]) { throw 'Configuration field ChromiumBypassList must be a string.' }
    $defaults.ChromiumBypassList = ConvertTo-ChromiumBypassList -Value $defaults.ChromiumBypassList
    foreach ($name in 'StartupTimeoutSeconds', 'ProxyTimeoutMilliseconds') {
        if ($defaults[$name] -isnot [int] -and $defaults[$name] -isnot [long]) {
            throw "Configuration field $name must be an integer."
        }
    }
    if ($defaults.StartupTimeoutSeconds -lt 1 -or $defaults.StartupTimeoutSeconds -gt 300) {
        throw 'Configuration field StartupTimeoutSeconds must be between 1 and 300.'
    }
    if ($defaults.ProxyTimeoutMilliseconds -lt 100 -or $defaults.ProxyTimeoutMilliseconds -gt 10000) {
        throw 'Configuration field ProxyTimeoutMilliseconds must be between 100 and 10000.'
    }
    if ($defaults.ProxyProbeTarget -isnot [string]) { throw 'Configuration field ProxyProbeTarget must be a string.' }
    $null = ConvertTo-ProxyProbeTarget -Target $defaults.ProxyProbeTarget
    foreach ($name in 'SkipWindowCheck', 'AllowRemoteProxy', 'UseChromiumProxy', 'RequireOwnerPath') {
        if ($defaults[$name] -isnot [bool]) { throw "Configuration field $name must be true or false." }
    }
    if ($AsSnapshot) {
        $names = @($defaults.psbase.Keys | Where-Object { $inputConfig.Contains($_) })
        return [pscustomobject]@{ config = [pscustomobject]$defaults; source = 'file'; sourcePath = $item.FullName; suppliedFields = $names }
    }
    return [pscustomobject]$defaults
}

function Get-LauncherPlanErrorContext {
    param([string]$Message)
    switch (Get-LauncherErrorCode $Message) {
        'mode_conflict' { return 'plan_mode' }
        'app_path_invalid' { return 'app_path' }
        'timeout_invalid' {
            if ($Message -match '^Startup') { return 'startup_timeout_range' }
            return 'proxy_timeout_range'
        }
        'arguments_invalid' {
            if ($Message -match '^Arguments must fit') { return 'command_limit' }
            if ($Message -match '^Pass either') { return 'argument_conflict' }
            return 'argument_input'
        }
        default { return Get-LauncherConfigurationErrorContext $Message }
    }
}

function Get-LauncherConfigurationHint {
    param([AllowEmptyString()] [string]$Context)
    if (-not $Context) { return $null }
    switch ($Context) {
        'missing_configuration' { return 'Select an existing profile or use -NoConfig for built-in defaults.' }
        'not_a_file' { return 'Point -ConfigPath at a JSON file rather than a directory.' }
        'read_failed' { return 'Check file access and close any exclusive writer.' }
        'invalid_encoding' { return 'Save the file as valid UTF-8. UTF-16 and UTF-32 need a byte-order mark.' }
        'size_limit' { return 'Reduce the profile to at most 1048576 bytes.' }
        'expected_object' { return 'Use a JSON object such as {} rather than an array or scalar.' }
        'empty_configuration' { return 'Use {} to request defaults instead of an empty file.' }
        'invalid_json' { return 'Use double quotes, no comments or trailing commas, and string arrays only for ArgumentList.' }
        'unknown_field' { return 'Compare property names with launcher.example.json; ArgumentList is also supported.' }
        'duplicate_field' { return 'Remove duplicate properties, including names differing only by case.' }
        'schema_type' { return 'Use an integer for SchemaVersion, not a quoted string.' }
        'schema_version' { return 'Use a compatible launcher or migrate the profile to SchemaVersion 1.' }
        'plan_mode' { return 'Use PlanOnly for offline rendering or ValidateOnly for a live proxy check, not both.' }
        'app_path' { return 'Use the absolute path to Antigravity.exe or leave the path empty for discovery.' }
        'argument_input' { return 'Use a JSON array of strings for ArgumentsJson and omit NUL characters.' }
        'command_limit' { return 'Shorten the full command to 32767 UTF-16 units including quoting, switches and executable path.' }
        'argument_conflict' { return 'Set ArgumentList to an array of strings or use Arguments, not both.' }
        'field_type_or_range' { return 'Check field types: booleans and integer timeouts must not be quoted.' }
        'startup_timeout_range' { return 'Set StartupTimeoutSeconds to 1 through 300 seconds.' }
        'proxy_timeout_range' { return 'Set ProxyTimeoutMilliseconds to 100 through 10000 milliseconds.' }
        'proxy_value' { return 'Use Auto or a local host with an explicit port, without credentials or a URL path.' }
        'probe_target' { return 'Use host:port or [IPv6]:port without a scheme, path or credentials.' }
        'discovery_source' { return 'Choose All, Environment, Windows, Clash or Listeners.' }
        'discovery_limit' { return 'Set DiscoveryMaxCandidates to an integer from 1 to 1024.' }
        'discovery_budget' { return 'Use 0 to disable the budget, or 100 to 120000 milliseconds.' }
        'owner_policy' { return 'Do not combine RequireOwnerPath and AllowRemoteProxy with an explicit proxy.' }
        'no_proxy_source' { return 'Choose All, Process, Windows or None for NoProxySource.' }
        'additional_no_proxy' { return 'Use a string with comma-separated host rules and no URL, credentials or control characters.' }
        'bypass_list' { return 'Supply at least one bypass rule; separate rules with commas or semicolons and omit control characters.' }
        default { return 'Check the profile against launcher.example.json and run -ConfigOnly again.' }
    }
}

function Get-LauncherRoutingWarnings {
    param($Options, [bool]$LocalOrAuto, [bool]$AllowRemote, [bool]$Chromium,
        [bool]$HasFileBypass, [string[]]$ExtraRules)
    if ($Options.serverSwitches -gt 1) { 'multiple_server_switches' }
    if ($Options.bypassSwitches -gt 1) { 'multiple_bypass_switches' }
    if ($Options.directMode) { 'direct_mode_switch' }
    if ($Options.hasPac) { 'pac_switch' }
    if ($Options.autoDetect) { 'auto_detect_switch' }
    if ($AllowRemote -and $LocalOrAuto) { 'remote_permission_unused' }
    if (-not $Chromium -and $HasFileBypass) { 'inactive_bypass_list' }
    if ($Chromium -and $Options.bypassSwitches -gt 0 -and $HasFileBypass) { 'file_bypass_overridden' }
    if ($ExtraRules -contains '*') { 'additional_bypass_all' }
}

function Get-LauncherWarningAdvice {
    param([string]$Code)
    switch ($Code) {
        'multiple_server_switches' { return 'Keep only one --proxy-server option or let the launcher add it.' }
        'multiple_bypass_switches' { return 'Combine the bypass rules into one --proxy-bypass-list option.' }
        'direct_mode_switch' { return 'Remove --no-proxy-server if Chromium should use the selected proxy.' }
        'pac_switch' { return 'Choose either --proxy-pac-url or explicit Chromium proxy options; avoid mixing both.' }
        'auto_detect_switch' { return 'Choose one Chromium proxy policy instead of combining automatic detection with explicit options.' }
        'remote_permission_unused' { return 'Remove AllowRemoteProxy when using Auto or a loopback proxy to keep listener checks enabled.' }
        'inactive_bypass_list' { return 'Enable UseChromiumProxy or remove the inactive ChromiumBypassList setting.' }
        'file_bypass_overridden' { return 'Remove the argument --proxy-bypass-list to let ChromiumBypassList supply the rules.' }
        'additional_bypass_all' { return 'Remove the standalone * from AdditionalNoProxy to avoid bypassing all destinations in compatible clients.' }
        default { return 'Review the file settings and command-line arguments together.' }
    }
}

function Assert-LauncherOwnerPolicy {
    param([string]$Proxy, [bool]$RequireOwnerPath, [bool]$AllowRemoteProxy)
    if ($Proxy -ine 'Auto' -and $RequireOwnerPath -and $AllowRemoteProxy) {
        throw 'RequireOwnerPath conflicts with protocol-only mode.'
    }
}

function Get-LauncherConfigCheck {
    [CmdletBinding()]
    param([string]$Path = '', [switch]$Required)

    # Return only allowlisted information. Even the profile path, candidate
    # hostname, target, arguments and unknown JSON keys can be sensitive.
    $result = [ordered]@{
        resultSchemaVersion = 1
        resultType = 'configuration'
        version = Get-LauncherVersion
        valid = $false
        source = 'unavailable'
        suppliedFields = @()
        warningCodes = @()
        warningDetails = @()
        requireOwnerPath = $null
        noProxySource = $null
        discoverySource = $null
        discoveryMaxCandidates = $null
        discoveryBudgetMilliseconds = $null
        additionalNoProxyCount = $null
        arguments = $null
        commandUnits = $null
        commandUnitsLowerBound = $null
        hint = $null
        proxySelection = $null
        proxyTransportScheme = $null
        errorCode = $null
        errorContext = $null
    }
    try {
        $snapshot = Read-LauncherConfig -Path $Path -Required:$Required -AsSnapshot
        $cfg = $snapshot.config
        $result.source = $snapshot.source
        $result.suppliedFields = $snapshot.suppliedFields
        $result.noProxySource = $cfg.NoProxySource
        $result.discoverySource = $cfg.DiscoverySource
        $result.discoveryMaxCandidates = $cfg.DiscoveryMaxCandidates
        $result.discoveryBudgetMilliseconds = $cfg.DiscoveryBudgetMilliseconds
        $result.requireOwnerPath = $cfg.RequireOwnerPath
        Assert-LauncherOwnerPolicy $cfg.Proxy $cfg.RequireOwnerPath $cfg.AllowRemoteProxy
        if ($cfg.Proxy -ieq 'Auto') {
            $result.proxySelection = 'auto'
        } else {
            $result.proxySelection = 'explicit'
            $endpoint = ConvertTo-ProxyUri -Proxy $cfg.Proxy -AllowRemote:$cfg.AllowRemoteProxy
            $result.proxyTransportScheme = $endpoint.Scheme
        }
        $serverText = if ($result.proxySelection -eq 'auto') { '' } else { ConvertTo-ProxyEndpointDisplay $endpoint }
        $command = New-LauncherCommandPlan -AppPath $cfg.AppPath -ProxyUrl $serverText -Arguments $cfg.Arguments -ArgumentList $cfg.ArgumentList -UseChromiumProxy:$cfg.UseChromiumProxy -ChromiumBypassList $cfg.ChromiumBypassList
        $result.arguments = $command.options
        if ($null -ne $cfg.ArgumentList) { $result.arguments.mode = 'list' }
        $result.commandUnitsLowerBound = $command.minimumUnits
        if ($command.complete) { $result.commandUnits = $command.minimumUnits }
        $additional = @(ConvertFrom-NoProxyValue @($cfg.AdditionalNoProxy))
        $result.additionalNoProxyCount = $additional.Count
        $local = ($result.proxySelection -eq 'auto' -or (Test-IsLocalProxyHost $endpoint.Host))
        $hasBypass = $snapshot.suppliedFields -contains 'ChromiumBypassList'
        $result.warningCodes = @(Get-LauncherRoutingWarnings $result.arguments $local $cfg.AllowRemoteProxy $cfg.UseChromiumProxy $hasBypass $additional)
        $result.warningDetails = @(foreach ($code in $result.warningCodes) {
            [pscustomobject]@{ code=$code; hint=Get-LauncherWarningAdvice $code }
        })
        $result.valid = $true
    } catch {
        $result.errorCode = Get-LauncherErrorCode -Message $_.Exception.Message
        $result.errorContext = Get-LauncherPlanErrorContext -Message $_.Exception.Message
        $result.hint = Get-LauncherConfigurationHint $result.errorContext
    }
    return [pscustomobject]$result
}

function Get-LauncherProfileSnapshot {
    param([string]$Path, [switch]$Required)
    $snapshot = Read-LauncherConfig -Path $Path -Required:$Required -AsSnapshot
    $config = $snapshot.config
    Assert-LauncherOwnerPolicy $config.Proxy $config.RequireOwnerPath $config.AllowRemoteProxy
    if ($config.Proxy -ieq 'Auto') {
        $config.Proxy = 'Auto'
    } else {
        $uri = ConvertTo-ProxyUri -Proxy $config.Proxy -AllowRemote:$config.AllowRemoteProxy
        $config.Proxy = Get-ProxyCandidateIdentity ([pscustomobject]@{ Uri=$uri })
    }
    $config.ProxyProbeTarget = ConvertTo-ProxyProbeTarget $config.ProxyProbeTarget
    return $snapshot
}

function Test-LauncherSettingEqual {
    param($Left, $Right)
    if ($null -eq $Left -or $null -eq $Right) { return ($null -eq $Left -and $null -eq $Right) }
    if ($Left -is [array] -or $Right -is [array]) {
        if ($Left -isnot [array] -or $Right -isnot [array] -or $Left.Count -ne $Right.Count) { return $false }
        for ($i=0; $i -lt $Left.Count; $i++) {
            if (-not [StringComparer]::Ordinal.Equals($Left[$i],$Right[$i])) { return $false }
        }
        return $true
    }
    if ($Left -is [string]) { return [StringComparer]::Ordinal.Equals($Left,$Right) }
    return ($Left -eq $Right)
}

function Compare-LauncherConfigProfiles {
    [CmdletBinding()]
    param([string]$Path, [switch]$Required, [Parameter(Mandatory)] [AllowEmptyString()] [string]$ComparePath)

    $report = [ordered]@{
        resultSchemaVersion = 1
        resultType = 'configuration_comparison'
        version = Get-LauncherVersion
        valid = $false
        sameSettings = $null
        source = 'unavailable'
        changedFields = @()
        onlySuppliedInBase = @()
        onlySuppliedInComparison = @()
        errorSide = $null
        errorCode = $null
        errorContext = $null
        hint = $null
    }
    try {
        $side = 'base'
        $a = Get-LauncherProfileSnapshot -Path $Path -Required:$Required
        $report.source = $a.source
        $side = 'comparison'
        $b = Get-LauncherProfileSnapshot -Path $ComparePath -Required
        # Only known property names ever leave this function. No values,
        # path strings, hashes of private settings or free-form errors.
        foreach ($field in $a.config.PSObject.Properties.Name) {
            if (-not (Test-LauncherSettingEqual $a.config.$field $b.config.$field)) { $report.changedFields += $field }
            $left = $a.suppliedFields -contains $field
            $right = $b.suppliedFields -contains $field
            if ($left -and -not $right) { $report.onlySuppliedInBase += $field }
            if ($right -and -not $left) { $report.onlySuppliedInComparison += $field }
        }
        $report.valid = $true
        $report.sameSettings = ($report.changedFields.Count -eq 0)
    } catch {
        $report.errorSide = $side
        $report.errorCode = Get-LauncherErrorCode $_.Exception.Message
        $report.errorContext = Get-LauncherConfigurationErrorContext $_.Exception.Message
        $report.hint = Get-LauncherConfigurationHint $report.errorContext
    }
    return [pscustomobject]$report
}

function Get-LauncherConfigMetadata {
    [CmdletBinding()]
    param([string]$Path = '')

    $result = [ordered]@{
        path = if ($Path) { $Path } else { $null }
        exists = $false
        bytes = $null
        lastWriteTimeUtc = $null
        loaded = $false
        schemaVersion = 1
        suppliedFields = @()
        additionalNoProxyCount = $null
        appPathConfigured = $null
        startupTimeoutSeconds = $null
        proxyTimeoutMilliseconds = $null
        argumentMode = $null
        argumentCount = $null
        proxySelection = $null
        proxyEndpoint = $null
        proxyIdentity = $null
        proxyTransportScheme = $null
        allowRemoteProxy = $null
        useChromiumProxy = $null
        proxyProbeTarget = $null
        error = $null
        errorCode = $null
        errorContext = $null
    }
    if (-not $Path) { return [pscustomobject]$result }
    try {
        try { $item = Get-Item -LiteralPath $Path -Force -ErrorAction Stop }
        catch [System.Management.Automation.ItemNotFoundException] { return [pscustomobject]$result }
        catch { throw 'Invalid launcher configuration: cannot inspect file.' }
        $result.exists = $true
        if ($item -isnot [IO.FileInfo]) { throw 'Launcher configuration must be a file.' }
        $result.bytes = [long]$item.Length
        $result.lastWriteTimeUtc = $item.LastWriteTimeUtc.ToString('o')
        # A missing optional profile is fine before inspection. If the file
        # disappears after we saw it, do not report built-in defaults as loaded.
        $snapshot = Read-LauncherConfig -Path $item.FullName -Required -AsSnapshot
        $config = $snapshot.config
        $result.suppliedFields = $snapshot.suppliedFields
        $result.additionalNoProxyCount = @(ConvertFrom-NoProxyValue @($config.AdditionalNoProxy)).Count
        $result.appPathConfigured = -not [string]::IsNullOrEmpty($config.AppPath)
        $result.startupTimeoutSeconds = $config.StartupTimeoutSeconds
        $result.proxyTimeoutMilliseconds = $config.ProxyTimeoutMilliseconds
        $result.schemaVersion = $config.SchemaVersion
        if ($null -ne $config.ArgumentList) {
            $result.argumentMode = 'list'
            $result.argumentCount = $config.ArgumentList.Count
        } elseif ($config.Arguments) {
            $result.argumentMode = 'raw'
            $result.argumentCount = @(Split-WindowsArgumentText $config.Arguments).Count
        } else {
            $result.argumentMode = 'none'
            $result.argumentCount = 0
        }
        $result.proxySelection = if ($config.Proxy -eq 'Auto') { 'auto' } else { 'explicit' }
        if ($config.Proxy -ne 'Auto') {
            $configuredUri = ConvertTo-ProxyUri -Proxy $config.Proxy -AllowRemote:$config.AllowRemoteProxy
            $configuredCandidate = [pscustomobject]@{ Uri = $configuredUri; Source = 'Configuration'; Sources = @('Configuration'); Port = $configuredUri.Port }
            $result.proxyEndpoint = ConvertTo-ProxyEndpointDisplay -Uri $configuredUri
            $result.proxyIdentity = Get-ProxyCandidateIdentity -Candidate $configuredCandidate
            $result.proxyTransportScheme = $configuredUri.Scheme
        }
        $result.allowRemoteProxy = [bool]$config.AllowRemoteProxy
        $result.useChromiumProxy = [bool]$config.UseChromiumProxy
        $result.proxyProbeTarget = ConvertTo-ProxyProbeTarget -Target $config.ProxyProbeTarget
        $result.loaded = $true
    } catch {
        $result.error = $_.Exception.Message
        $result.errorCode = Get-LauncherErrorCode -Message $result.error
        $result.errorContext = Get-LauncherConfigurationErrorContext -Message $result.error
    }
    return [pscustomobject]$result
}

function Test-LauncherHostLabels {
    param([string]$Name)

    if ($Name.EndsWith('.')) { $Name = $Name.Substring(0, $Name.Length - 1) }
    if (-not $Name.Length -or $Name.Length -gt 253 -or $Name -cmatch '[^a-zA-Z0-9.-]') { return $false }
    foreach ($label in $Name.Split('.')) {
        if (-not $label.Length -or $label.Length -gt 63 -or $label.StartsWith('-') -or $label.EndsWith('-')) { return $false }
    }
    return $true
}

function Test-CanonicalHostNumber {
    param([string]$Name)

    # Only all-numeric labels or legacy-style numeric literals need this rule.
    if ($Name -notmatch '^(?:0x[0-9a-f]+|[0-9]*)(?:\.(?:0x[0-9a-f]+|[0-9]*))*\z') { return $true }
    if ($Name -notmatch '^(?:0|[1-9][0-9]{0,2})(?:\.(?:0|[1-9][0-9]{0,2})){3}\z') { return $false }
    foreach ($octet in $Name.Split('.')) { if ([int]$octet -gt 255) { return $false } }
    return $true
}

function ConvertTo-ProxyUri {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()] [string]$Proxy,

        [switch]$AllowRemote
    )

    $value = $Proxy.Trim()
    if (-not $value) { throw 'Proxy URL is empty.' }
    if ($Proxy -match '[\x00-\x1f\x7f]' -or $value -match '[\s"\\]') {
        throw 'Proxy URL must not contain control characters, spaces, quotes or backslashes.'
    }
    if ($value.Contains('@')) {
        throw 'Proxy credentials are not accepted by this launcher.'
    }
    if ($value -notmatch '^[a-z][a-z0-9+.-]*://') { $value = "http://$value" }

    # Validate raw authority before System.Uri can supply a default port,
    # strip an empty userinfo component or normalize paths such as /a/...
    if ($value -notmatch '^[a-z][a-z0-9+.-]*://(?<rawHost>\[[0-9a-f:.]+\]|[^/:?#%@\[\]]+):[0-9]{1,5}/?$') {
        throw 'Proxy URL must include an explicit host and port without a path, query or fragment.'
    }
    $rawHost = $Matches.rawHost
    if (-not $rawHost.StartsWith('[') -and -not (Test-LauncherHostLabels $rawHost)) {
        throw 'Proxy URL must contain a valid ASCII hostname or IP address.'
    }
    if (-not (Test-CanonicalHostNumber $rawHost)) {
        throw 'Proxy URL must use four decimal octets for IPv4 without leading zeroes.'
    }
    $uri = $null
    if (-not [Uri]::TryCreate($value, [UriKind]::Absolute, [ref]$uri) -or
        [string]::IsNullOrWhiteSpace($uri.Host) -or $uri.Port -lt 1 -or $uri.Port -gt 65535) {
        throw 'Invalid proxy URL: expected a host and port from 1 to 65535.'
    }
    if ($uri.Scheme -notin @('http', 'https', 'socks5', 'socks5h')) {
        throw 'Unsupported proxy scheme. Use http, https, socks5, or socks5h.'
    }
    if (-not $AllowRemote -and -not (Test-IsLocalProxyHost -HostName $uri.Host)) {
        throw 'Only a local proxy is accepted by default (use -AllowRemoteProxy only when intended).'
    }
    return $uri
}

function ConvertTo-ProxyProbeTarget {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [AllowEmptyString()] [string]$Target)

    $value = $Target.Trim()
    if ($Target -match '[\x00-\x1f\x7f]' -or $value -notmatch '^(?<host>\[[0-9A-Fa-f:.]+\]|[A-Za-z0-9.-]+):(?<port>[0-9]{1,5})$') {
        throw 'ProxyProbeTarget must be a host:port pair, such as www.googleapis.com:443 or [::1]:443.'
    }
    $port = 0
    if (-not [int]::TryParse($Matches['port'], [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
        throw 'ProxyProbeTarget port must be between 1 and 65535.'
    }
    $hostText = $Matches['host']
    if ($hostText.StartsWith('[')) {
        $address = $null
        $rawAddress = $hostText.Trim('[', ']')
        if (-not [Net.IPAddress]::TryParse($rawAddress, [ref]$address) -or
            $address.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetworkV6) {
            throw 'ProxyProbeTarget contains an invalid IPv6 address.'
        }
        $hostText = "[$($address.ToString())]"
    } else {
        if (-not (Test-LauncherHostLabels $hostText) -or -not (Test-CanonicalHostNumber $hostText)) {
            throw 'ProxyProbeTarget contains an invalid hostname.'
        }
        $hostText = $hostText.ToLowerInvariant()
    }
    return "${hostText}:$port"
}

function New-ProxyCandidate {
    param(
        [Parameter(Mandatory)] [string]$Value,
        [Parameter(Mandatory)] [string]$Source
    )

    try {
        $uri = ConvertTo-ProxyUri -Proxy $Value
        return [pscustomobject]@{
            Uri     = $uri
            Source  = $Source
            Sources = @($Source)
            Port    = $uri.Port
        }
    } catch {
        Write-Verbose "Ignoring proxy candidate from ${Source}: $($_.Exception.Message)"
    }
}

function ConvertTo-ProxyTlsServerName {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [Uri]$Uri)

    $serverName = $Uri.DnsSafeHost.Trim('[', ']')
    if ([string]::IsNullOrWhiteSpace($serverName)) {
        throw 'HTTPS proxy URI does not contain a TLS server name.'
    }
    $address = $null
    if ([Net.IPAddress]::TryParse($serverName, [ref]$address)) {
        return $address.ToString()
    }
    return $serverName.ToLowerInvariant()
}

function ConvertTo-ProxyConnectHost {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [Uri]$Uri)

    $hostText = $Uri.DnsSafeHost.Trim('[', ']')
    if ($hostText -ieq 'localhost') { return '127.0.0.1' }
    if ([string]::IsNullOrWhiteSpace($hostText)) { throw 'Proxy URI does not contain a connectable host.' }
    $address = $null
    if ([Net.IPAddress]::TryParse($hostText, [ref]$address)) { return $address.ToString() }
    return $hostText
}

function Wait-ProxyTask {
    param(
        [Threading.Tasks.Task]$Task,
        [Diagnostics.Stopwatch]$Clock,
        [int]$TimeoutMilliseconds
    )

    # Connect, TLS, writes and all fragments share a single monotonic budget.
    $remaining = $TimeoutMilliseconds - $Clock.ElapsedMilliseconds
    if ($remaining -le 0 -or -not $Task.Wait([int]$remaining)) {
        throw [TimeoutException]::new('Proxy probe timed out.')
    }
}

function ConvertFrom-ProxyStatusLine {
    param([AllowEmptyString()] [string]$Line)
    # Accept the traditional HTTP/1.x tab/absent phrase variants. The
    # numeric result is the only part safe to put into diagnostics.
    if ($Line -cmatch '^HTTP/1\.[01][ \t]+(?<status>[1-5][0-9]{2})(?:[ \t]+[^\x00-\x08\x0a-\x1f\x7f]*)?\z') {
        return [int]$Matches.status
    }
    return $null
}

function Get-Socks5MethodResult {
    param([byte[]]$Reply)
    # Only no-auth is offered. Do not negotiate a method not offered or
    # send further data. The greeting is not an end-to-end SOCKS CONNECT.
    if ($null -eq $Reply -or $Reply.Length -ne 2) { return 'incomplete' }
    if ($Reply[0] -ne 5) { return 'wrong_version' }
    switch ([int]$Reply[1]) {
        0 { return 'no_auth' }
        1 { return 'gssapi_not_offered' }
        2 { return 'auth_required' }
        255 { return 'no_acceptable_method' }
        default { return 'method_not_offered' }
    }
}

function Get-ConnectDisposition {
    param($Status)
    if ($null -eq $Status) { return $null }
    if ($Status -ge 200 -and $Status -lt 300) { return 'tunnel_acknowledged' }
    if ($Status -ge 300 -and $Status -lt 400) { return 'redirect_not_followed' }
    switch ($Status) {
        101 { return 'unexpected_upgrade' }
        403 { return 'forbidden' }
        405 { return 'connect_not_supported' }
        501 { return 'connect_not_supported' }
        408 { return 'response_timeout' }
        504 { return 'response_timeout' }
        429 { return 'rate_limited' }
        502 { return 'bad_gateway' }
        503 { return 'unavailable' }
        407 { return 'authentication_required' }
        default { return 'rejected' }
    }
}

function Test-ProxyProtocol {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [pscustomobject]$Candidate,
        [int]$TimeoutMilliseconds = 1500,
        [string]$ConnectTarget = 'www.googleapis.com:443'
    )

    $TimeoutMilliseconds = Assert-ProxyTimeoutMilliseconds -TimeoutMilliseconds $TimeoutMilliseconds
    $ConnectTarget = ConvertTo-ProxyProbeTarget -Target $ConnectTarget
    $scheme = $Candidate.Uri.Scheme
    $result = [pscustomobject]@{
        Ok = $false; Protocol = $scheme; TransportScheme = $scheme
        HttpDisposition = $null
        HttpHeaderCount = $null
        HttpHeadBytes = $null
        InformationalCount = 0
        SocksMethodResult = $null
        ProbeTimeoutMilliseconds = $TimeoutMilliseconds
        ProbeElapsedMilliseconds = 0
        ProbePhase = 'connect'
        ProbeScope = 'tcp_connect'
        StatusCode = $null; Code = 'probe_exception'; Detail = 'Proxy exchange failed.'
    }
    $connectHost = ConvertTo-ProxyConnectHost -Uri $Candidate.Uri
    $address = $null
    $client = if ([Net.IPAddress]::TryParse($connectHost, [ref]$address)) {
        [Net.Sockets.TcpClient]::new($address.AddressFamily)
    } else { [Net.Sockets.TcpClient]::new() }
    $tlsStream = $null
    $phase = 'connect'
    $budget = @{ Clock = [Diagnostics.Stopwatch]::StartNew(); TimeoutMilliseconds = $TimeoutMilliseconds }
    try {
        Wait-ProxyTask -Task $client.ConnectAsync($connectHost, $Candidate.Port) @budget
        $stream = $client.GetStream()
        if ($scheme -eq 'https') {
            $phase = 'tls'
            $tlsStream = [Net.Security.SslStream]::new($stream, $false)
            $serverName = ConvertTo-ProxyTlsServerName -Uri $Candidate.Uri
            Wait-ProxyTask -Task $tlsStream.AuthenticateAsClientAsync($serverName) @budget
            $stream = $tlsStream
        }

        if ($scheme -in @('socks5', 'socks5h')) {
            $phase = 'socks5'
            $result.Protocol = 'socks5'
            $hello = [byte[]](5, 1, 0)
            Wait-ProxyTask -Task $stream.WriteAsync($hello, 0, $hello.Length) @budget
            $reply = Read-ProxyExactBytes -Stream $stream -Count 2 @budget
            $result.SocksMethodResult = Get-Socks5MethodResult $reply
            if ($result.SocksMethodResult -eq 'no_auth') {
                $result.Ok = $true
                $result.Code = 'ok'
                $result.Detail = 'SOCKS5 no-auth handshake succeeded.'
            } elseif ($result.SocksMethodResult -eq 'auth_required') {
                $result.Code = 'socks5_auth_required'
                $result.Detail = 'SOCKS5 requires credentials.'
            } else {
                $result.Code = 'socks5_handshake_rejected'
                $result.Detail = 'SOCKS5 handshake rejected.'
            }
            return $result
        }

        $phase = 'http'
        $result.Protocol = 'http'
        $request = "CONNECT $ConnectTarget HTTP/1.1`r`nHost: $ConnectTarget`r`nProxy-Connection: Keep-Alive`r`n`r`n"
        $bytes = [Text.Encoding]::ASCII.GetBytes($request)
        Wait-ProxyTask -Task $stream.WriteAsync($bytes, 0, $bytes.Length) @budget
        $head = Read-ProxyHttpResponse -Stream $stream @budget
        if ($head) {
            $result.StatusCode = $head.StatusCode
            $result.HttpDisposition = Get-ConnectDisposition $head.StatusCode
            $result.InformationalCount = $head.InformationalCount
            $result.HttpHeaderCount = $head.HeaderCount
            $result.HttpHeadBytes = $head.HeadBytes
        }
        # RFC 9110 section 9.3.6: any 2xx CONNECT response establishes a tunnel.
        if ($result.StatusCode -ge 200 -and $result.StatusCode -lt 300) {
            $result.Ok = $true
            $result.Code = 'ok'
            $result.Detail = "HTTP CONNECT succeeded ($($result.StatusCode))."
        } elseif ($result.StatusCode -eq 407) {
            $result.Code = 'http_auth_required'
            $result.Detail = 'HTTP proxy requires credentials (407).'
        } elseif (-not $head) {
            $result.Code = 'http_response_missing'
            $result.Detail = 'HTTP CONNECT response missing.'
        } else {
            $result.Code = 'http_connect_rejected'
            $result.Detail = if ($result.StatusCode) { "HTTP CONNECT rejected ($($result.StatusCode))." } else { 'Invalid HTTP CONNECT response.' }
        }
    } catch {
        # Do not infer transport state from localized exception messages.
        $cause = $_.Exception.GetBaseException()
        if ($cause -is [TimeoutException] -or
            ($cause -is [Net.Sockets.SocketException] -and $cause.SocketErrorCode -eq 'TimedOut')) {
            $result.Code = 'probe_timeout'
            $result.Detail = 'Proxy probe timed out.'
        } elseif ($phase -eq 'connect') {
            $result.Code = 'tcp_connect_failed'
            $result.Detail = 'TCP connect failed.'
        } elseif ($phase -eq 'tls') {
            $result.Code = 'tls_handshake_failed'
            $result.Detail = 'TLS handshake failed.'
        } elseif ($phase -eq 'socks5' -and $cause -is [IO.EndOfStreamException]) {
            $result.Code = 'socks5_handshake_rejected'
            $result.SocksMethodResult = 'incomplete'
            $result.Detail = 'SOCKS5 handshake was incomplete.'
        } elseif ($phase -eq 'http' -and $cause -is [FormatException]) {
            $result.Code = 'http_headers_invalid'
            $result.Detail = 'Invalid or excessive HTTP response fields.'
        } elseif ($phase -eq 'http' -and $cause -is [IO.InvalidDataException]) {
            $result.Code = 'http_response_incomplete'
            $result.Detail = 'HTTP response head exceeded a size limit or was incomplete.'
        }
    } finally {
        $budget.Clock.Stop()
        $result.ProbePhase = $phase
        $result.ProbeScope = switch ($phase) {
            'http' { 'http_connect' }
            'socks5' { 'socks5_greeting' }
            'tls' { 'proxy_tls' }
            default { 'tcp_connect' }
        }
        $result.ProbeElapsedMilliseconds = [int][Math]::Min([int]::MaxValue, $budget.Clock.ElapsedMilliseconds)
        $client.Dispose()
        if ($tlsStream) { $tlsStream.Dispose() }
    }
    return $result
}

function Read-ProxyExactBytes {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [IO.Stream]$Stream,
        [Parameter(Mandatory)] [ValidateRange(1, 65536)] [int]$Count,
        [Diagnostics.Stopwatch]$Clock = [Diagnostics.Stopwatch]::StartNew(),
        [int]$TimeoutMilliseconds = 1500
    )

    $buffer = [byte[]]::new($Count)
    $offset = 0
    while ($offset -lt $Count) {
        $task = $Stream.ReadAsync($buffer, $offset, $Count - $offset)
        Wait-ProxyTask -Task $task -Clock $Clock -TimeoutMilliseconds $TimeoutMilliseconds
        if ($task.Result -le 0) { throw [IO.EndOfStreamException]::new('Proxy stream ended early.') }
        $offset += $task.Result
    }
    return ,$buffer
}

function Test-ProxyHttpField {
    param([string]$Line)
    # HTTP field-name is an ASCII token. A colon and an empty value are
    # valid; embedded CR, other controls and obsolete folding are not.
    return $Line -cmatch '^[!#$%&''*+.^_`|~0-9A-Za-z-]+:[^\x00-\x08\x0a-\x1f\x7f]*\z'
}

function Read-ProxyHttpResponse {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [IO.Stream]$Stream,
        [ValidateRange(16,65536)] [int]$MaxBytes = 32768,
        [ValidateRange(12,8192)] [int]$MaxStatusBytes = 4096,
        [Diagnostics.Stopwatch]$Clock = [Diagnostics.Stopwatch]::StartNew(),
        [int]$TimeoutMilliseconds = 1500
    )

    # A disposable CONNECT probe must receive the final blank line before
    # accepting a tunnel. Search only new bytes, including a split CR/LF.
    $buffer = [byte[]]::new($MaxBytes)
    $used = $cursor = $lineStart = $fields = $info = 0
    $expectStatus = $true
    $status = $null
    $incomplete = 'Incomplete or oversized HTTP response head.'
    while ($used -lt $MaxBytes) {
        $task = $Stream.ReadAsync($buffer, $used, [Math]::Min(4096, $MaxBytes - $used))
        Wait-ProxyTask -Task $task -Clock $Clock -TimeoutMilliseconds $TimeoutMilliseconds
        if ($task.Result -le 0) { break }
        $used += $task.Result
        while ($cursor -lt $used) {
            $end = [Array]::IndexOf($buffer, [byte]10, $cursor, ($used - $cursor))
            if ($end -lt 0) {
                $cursor = $used
                if ($expectStatus -and $used - $lineStart -ge $MaxStatusBytes) {
                    throw [IO.InvalidDataException]::new($incomplete)
                }
                break
            }
            if ($end -le $lineStart -or $buffer[$end-1] -ne 13) { throw [IO.InvalidDataException]::new($incomplete) }
            $length = $end - $lineStart - 1
            if ($expectStatus) {
                if ($length + 2 -gt $MaxStatusBytes) { throw [IO.InvalidDataException]::new($incomplete) }
                $line = [Text.Encoding]::ASCII.GetString($buffer, $lineStart, $length)
                $status = ConvertFrom-ProxyStatusLine $line
                $expectStatus = $false
            } elseif (-not $length) {
                if ($status -ge 100 -and $status -lt 200 -and $status -ne 101) {
                    $info++
                    if ($info -gt 8) { throw [IO.InvalidDataException]::new('Too many informational responses.') }
                    $fields = 0
                    $expectStatus = $true
                } else {
                    return [pscustomobject]@{ StatusCode=$status; HeaderCount=$fields; HeadBytes=($end+1); InformationalCount=$info }
                }
            } else {
                $field = [Text.Encoding]::ASCII.GetString($buffer, $lineStart, $length)
                if (-not (Test-ProxyHttpField $field)) { throw [FormatException]::new('Invalid HTTP header field.') }
                $fields++
                if ($fields -gt 128) { throw [FormatException]::new('Too many HTTP header fields.') }
            }
            $cursor = $lineStart = $end + 1
        }
    }
    if ($used -eq 0) { return $null }
    throw [IO.InvalidDataException]::new($incomplete)
}

function ConvertFrom-NetstatListenerLine {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [AllowEmptyString()] [string]$Line)

    if ($Line -match '[\r\n\x00]') { return $null }
    # Use Unicode escapes so a BOM-less script works under legacy code pages.
    if ($Line -notmatch '^\s*TCP(?:v6)?\s+(?:\[(?<ip>[0-9a-f:.]+)\]|(?<ip>[0-9.]+)):(?<port>[0-9]{1,5})\s+\S+\s+(?:LISTENING|LISTEN|(?:\u6b63\u5728)?\u4fa6\u542c)\s+(?<pid>[0-9]+)\s*$') { return $null }
    $ownerId = 0
    $ip = $null
    $port = [int]$Matches.port
    if ($port -lt 1 -or $port -gt 65535 -or
        -not [int]::TryParse($Matches.pid, [ref]$ownerId) -or $ownerId -lt 1 -or
        -not (Test-CanonicalHostNumber $Matches.ip) -or
        -not [Net.IPAddress]::TryParse($Matches.ip, [ref]$ip)) { return $null }
    [pscustomobject]@{
        LocalAddress = $ip.ToString()
        LocalPort = $port
        OwningProcess = $ownerId
    }
}

function ConvertFrom-ClashPortValue {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [string]$Value)

    $clean = $Value.Trim()
    if ($clean -match '^(?:"(?<quoted>\d{1,5})"|''(?<quotedSingle>\d{1,5})''|(?<plain>\d{1,5}))$') {
        $text = if ($Matches['quoted']) { $Matches['quoted'] } elseif ($Matches['quotedSingle']) { $Matches['quotedSingle'] } else { $Matches['plain'] }
        $port = 0
        if ([int]::TryParse($text, [ref]$port) -and $port -ge 1 -and $port -le 65535) { return $port }
    }
    return $null
}

function ConvertTo-LocalListenerAddress {
    param([string]$Address)
    $ip = $null
    if (-not $Address -or $Address -match '\s' -or -not (Test-CanonicalHostNumber $Address)) { return $null }
    if (-not [Net.IPAddress]::TryParse($Address, [ref]$ip)) { return $null }
    if ($ip.IsIPv4MappedToIPv6) { $ip = $ip.MapToIPv4() }
    if ([Net.IPAddress]::IsLoopback($ip) -or $ip.Equals([Net.IPAddress]::Any) -or $ip.Equals([Net.IPAddress]::IPv6Any)) {
        return $ip.ToString()
    }
    return $null
}

function ConvertTo-LocalListenerRow {
    param($Row, [int]$LocalPort = 0)
    if ($null -eq $Row) { return }
    foreach ($key in 'LocalPort','OwningProcess','LocalAddress') {
        if (-not $Row.PSObject.Properties[$key]) { return }
    }
    try {
        $port = 0
        $owner = 0
        $style = [Globalization.NumberStyles]::None
        $culture = [Globalization.CultureInfo]::InvariantCulture
        if (-not [int]::TryParse([string]$Row.LocalPort, $style, $culture, [ref]$port) -or
            $port -lt 1 -or $port -gt 65535 -or ($LocalPort -and $port -ne $LocalPort)) { return }
        if (-not [int]::TryParse([string]$Row.OwningProcess, $style, $culture, [ref]$owner) -or $owner -lt 1) { return }
        $address = ConvertTo-LocalListenerAddress $Row.LocalAddress
        if ($address) {
            [pscustomobject]@{ LocalAddress = $address; LocalPort = $port; OwningProcess = $owner }
        }
    } catch { Write-Verbose 'Skipping an unreadable listener row.' }
}

function Get-LocalTcpListeners {
    [CmdletBinding()]
    param([ValidateRange(0,65535)] [int]$LocalPort = 0)

    try {
        $rows = @(Get-NetTCPConnection -State Listen -ErrorAction Stop)
    } catch {
        Write-Verbose 'Get-NetTCPConnection unavailable; trying netstat.'
        $netstat = Get-Command netstat.exe -ErrorAction SilentlyContinue
        if (-not $netstat) { throw 'Neither Get-NetTCPConnection nor netstat.exe is available.' }
        # -p tcp can omit TCPv6 rows. Parse only TCP listening rows below.
        $lines = @(& $netstat.Source -ano 2>$null)
        if ($LASTEXITCODE -ne 0) { throw 'netstat.exe failed to enumerate TCP listeners.' }
        $rows = foreach ($line in $lines) {
            $row = ConvertFrom-NetstatListenerLine -Line ([string]$line)
            if ($row) { $row }
        }
    }
    foreach ($row in $rows) { ConvertTo-LocalListenerRow -Row $row -LocalPort $LocalPort }
}

function Get-ProxyOwnerEvidence {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [int]$ProcessId)

    $result = [pscustomobject]@{
        ProcessId = $ProcessId
        ProcessName = $null
        ExecutablePath = $null
        NameMatched = $false
        PathMatched = $false
        Recognized = $false
        Reason = 'process_not_found'
    }
    if ($ProcessId -le 0) { return $result }
    try {
        $items = @(Get-Process -Id $ProcessId -ErrorAction SilentlyContinue)
        if ($items.Count -eq 0) { return $result }
        if ($items.Count -ne 1) { $result.Reason = 'process_ambiguous'; return $result }
        $process = $items[0]
        if ($process.PSObject.Properties['Id'] -and $process.Id -ne $ProcessId) {
            $result.Reason = 'process_id_mismatch'
            return $result
        }
        $name = $process.ProcessName
        if ($name -isnot [string] -or [string]::IsNullOrWhiteSpace($name)) { throw 'No process name.' }
    } catch {
        $result.Reason = 'process_query_failed'
        return $result
    }
    $result.ProcessName = $name
    $result.NameMatched = $name -match $script:ProxyProcessNamePattern -and $name -notmatch '[\x00-\x1f\\/]'
    if (-not $result.NameMatched) { $result.Reason = 'process_name_not_allowed'; return $result }

    $path = $null
    try { $path = $process.Path } catch { Write-Verbose 'Process path is unavailable.' }
    if ($null -eq $path -or ($path -is [string] -and $path.Length -eq 0)) {
        # Preserve compatibility when access to the executable path is denied.
        $result.Reason = 'name_allowed_path_unavailable'
        $result.Recognized = $true
        return $result
    }
    $result.Reason = 'executable_name_mismatch'
    if ($path -isnot [string] -or $path -match '[\x00-\x1f]') { return $result }
    try {
        if ($path -notmatch '^(?:[a-z]:[\\/]|\\\\)' -or [IO.Path]::GetFileName($path) -ine "$name.exe") { return $result }
    } catch { return $result }
    $result.ExecutablePath = $path
    $result.PathMatched = $true
    $result.Recognized = $true
    $result.Reason = 'name_and_path_match'
    return $result
}

function ConvertFrom-WindowsProxyServerEntry {
    [CmdletBinding()]
    param([AllowEmptyString()] [string]$Value = '')

    $clean = $Value.Trim()
    if (-not $clean -or $Value -match '[\x00-\x1f\x7f-\x9f\u2028\u2029]') { return $null }
    $kind = 'http'
    $proxyValue = $clean
    if ($clean -match '^(?<kind>https?|socks(?:5h?)?) *= *(?<value>.+)$') {
        $kind = $Matches.kind.ToLowerInvariant()
        $proxyValue = $Matches.value.Trim()
    }
    if (-not $proxyValue -or $proxyValue.Contains('=')) { return $null }
    if ($proxyValue -notmatch '^[a-z][a-z0-9+.-]*://') {
        $scheme = if ($kind -match '^socks') { 'socks5' } else { $kind }
        $proxyValue = "${scheme}://$proxyValue"
    }
    [pscustomobject]@{ Kind = $kind; Proxy = $proxyValue }
}

function Get-WindowsProxyCandidates {
    [CmdletBinding()]
    param()
    try {
        $settings = Get-ItemProperty -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' -ErrorAction Stop
    } catch {
        Write-Verbose 'Windows proxy settings unavailable.'
        return
    }
    if (-not $settings -or -not $settings.PSObject.Properties['ProxyServer'] -or $settings.ProxyServer -isnot [string]) { return }
    if ($settings.PSObject.Properties['ProxyEnable']) {
        $flag = $settings.ProxyEnable
        # [bool]'0' is true in PowerShell; accept only explicit enabled values.
        if ($flag -is [bool]) { if (-not $flag) { return } }
        elseif ($flag -is [int] -or $flag -is [long] -or $flag -is [uint32] -or $flag -is [string]) {
            if ([string]$flag -cne '1') { return }
        } else { return }
    }
    foreach ($part in ($settings.ProxyServer -split ';')) {
        $entry = ConvertFrom-WindowsProxyServerEntry -Value $part
        if ($entry) { New-ProxyCandidate -Value $entry.Proxy -Source "Windows proxy ($($entry.Kind))" }
    }
}

function ConvertFrom-ClashListenerSettings {
    param([AllowEmptyString()] [string]$Text, [string]$FileName = 'config.yaml')
    # A small scalar reader, not a general YAML implementation. Only one
    # document and one top-level definition per listener are unambiguous.
    $lines = $Text -split '\r\n?|\n'
    $raw = @{}
    $started = $false
    foreach ($line in $lines) {
        if ($line -match '^[ \t]*(?:#|$)') { continue }
        if ($line -cmatch '^---(?:[ \t]+(?:#.*)?)?$') {
            if ($started) { return }
            $started = $true
            continue
        }
        if ($line -cmatch '^\.\.\.(?:[ \t]+(?:#.*)?)?$') { break }
        $started = $true
        if ($line -cnotmatch '^(?<key>mixed-port|port|socks-port)[ \t]*:(?<data>.*)$') { continue }
        $key = $Matches.key
        if ($raw.ContainsKey($key)) { $raw[$key] = $null; continue }
        $data = $Matches.data -replace '[ \t]+#.*$',''
        $raw[$key] = $data.Trim()
    }
    foreach ($key in 'mixed-port','port','socks-port') {
        if (-not $raw[$key]) { continue }
        $port = ConvertFrom-ClashPortValue -Value $raw[$key]
        if ($null -eq $port) { continue }
        $scheme = if ($key -eq 'socks-port') { 'socks5' } else { 'http' }
        New-ProxyCandidate -Value "${scheme}://127.0.0.1:$port" -Source "Clash runtime: $FileName/$key"
    }
}

function Get-ClashProxyCandidates {
    param([string]$AppData = $env:APPDATA)
    if (-not $AppData) { return }
    try { $base = Join-Path $AppData 'io.github.clash-verge-rev.clash-verge-rev' -ErrorAction Stop }
    catch { return }
    foreach ($file in 'clash-verge.yaml','config.yaml','verge.yaml') {
        try {
            $path = Join-Path $base $file -ErrorAction Stop
            if (-not (Test-Path -LiteralPath $path -PathType Leaf -ErrorAction Stop)) { continue }
            $text = Read-BoundedTextFile -Path $path
        } catch { continue }
        ConvertFrom-ClashListenerSettings -Text $text -FileName $file
    }
}

function Get-EnvironmentProxyCandidates {
    # Windows variable names are case insensitive. Query each once.
    $names = @('HTTP_PROXY','HTTPS_PROXY','ALL_PROXY')
    if ([Environment]::OSVersion.Platform -ne 'Win32NT') { $names += @('http_proxy','https_proxy','all_proxy') }
    foreach ($name in $names) {
        $value = [Environment]::GetEnvironmentVariable($name, 'Process')
        if (-not [string]::IsNullOrWhiteSpace($value)) { New-ProxyCandidate -Value $value -Source "Environment: $name" }
    }
}

function Get-ActiveProxyCandidates {
    # Cache only within this inventory. Validation always requests fresh
    # owner evidence; a PID observed during enumeration can disappear.
    $owners = @{}
    try {
        $listeners = @(Get-LocalTcpListeners | Sort-Object LocalPort, LocalAddress, OwningProcess)
    } catch { Write-Verbose 'Active listener discovery unavailable.'; return }
    foreach ($listener in $listeners) {
        $address = ConvertTo-LocalListenerAddress $listener.LocalAddress
        if (-not $address) { continue }
        $id = [int]$listener.OwningProcess
        if (-not $owners.ContainsKey($id)) { $owners[$id] = Get-ProxyOwnerEvidence -ProcessId $id }
        $owner = $owners[$id]
        if (-not $owner -or -not $owner.Recognized) { continue }
        if ($address -eq '0.0.0.0') { $address = '127.0.0.1' }
        if ($address -eq '::') { $address = '::1' }
        if ($address.Contains(':')) { $address = "[$address]" }
        foreach ($scheme in 'http','socks5') {
            New-ProxyCandidate -Value "${scheme}://$($address):$($listener.LocalPort)" -Source "Active listener: $($owner.ProcessName)/$($listener.LocalPort)"
        }
    }
}

function Get-ProxyCandidates {
    [CmdletBinding()]
    param([ValidateSet('All','Environment','Windows','Clash','Listeners')] [string]$DiscoverySource = 'All')

    $candidates = @(
        if ($DiscoverySource -in 'All','Environment') { Get-EnvironmentProxyCandidates }
        if ($DiscoverySource -in 'All','Windows') { Get-WindowsProxyCandidates }
        if ($DiscoverySource -in 'All','Clash') { Get-ClashProxyCandidates }
        if ($DiscoverySource -in 'All','Listeners') { Get-ActiveProxyCandidates }
    )
    Merge-ProxyCandidates -Candidates $candidates
}

function Get-ProxyCandidateIdentity {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [pscustomobject]$Candidate)

    $hostText = $Candidate.Uri.Host.Trim('[', ']').ToLowerInvariant()
    $address = $null
    if ([Net.IPAddress]::TryParse($hostText, [ref]$address)) { $hostText = $address.ToString() }
    if ($hostText -match ':') { $hostText = "[$hostText]" }
    return '{0}://{1}:{2}' -f $Candidate.Uri.Scheme.ToLowerInvariant(), $hostText, $Candidate.Uri.Port
}

function Merge-ProxyCandidates {
    [CmdletBinding()]
    param([AllowEmptyCollection()] [object[]]$Candidates = @())

    # Never append a source to the caller's object. A report and a subsequent
    # selection can share candidate inputs without inheriting stale provenance.
    $seen = [Collections.Generic.Dictionary[string,object]]::new([StringComparer]::Ordinal)
    $ordered = [Collections.Generic.List[object]]::new()
    foreach ($candidate in $Candidates) {
        if ($null -eq $candidate) { continue }
        $key = Get-ProxyCandidateIdentity -Candidate $candidate
        if (-not $seen.ContainsKey($key)) {
            $copy = $candidate.PSObject.Copy()
            $entry = [pscustomobject]@{
                candidate = $copy
                sources = [Collections.Generic.List[string]]::new()
                unique = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
            }
            $seen.Add($key, $entry)
            $ordered.Add($entry)
        }
        $entry = $seen[$key]
        foreach ($label in (@($candidate.Source) + @($candidate.Sources))) {
            if (-not [string]::IsNullOrWhiteSpace($label) -and $entry.unique.Add($label)) {
                $entry.sources.Add($label)
            }
        }
    }
    foreach ($entry in $ordered) {
        $entry.candidate.Sources = $entry.sources.ToArray()
        $entry.candidate
    }
}

function Get-ProxyProbeSummary {
    param($Validation)
    if ($null -eq $Validation) { return $null }
    if ($Validation.PSObject.Properties['ProbeSummary']) { return $Validation.ProbeSummary }
    if (-not $Validation.PSObject.Properties['ProbeScope']) { return $null }
    [pscustomobject]@{
        scope = $Validation.ProbeScope
        phase = $Validation.ProbePhase
        elapsedMilliseconds = $Validation.ProbeElapsedMilliseconds
        timeoutMilliseconds = $Validation.ProbeTimeoutMilliseconds
        socksMethod = $Validation.SocksMethodResult
        interimResponses = $Validation.InformationalCount
        httpHeaderCount = $Validation.HttpHeaderCount
        httpHeadBytes = $Validation.HttpHeadBytes
        httpDisposition = if ($Validation.PSObject.Properties['HttpDisposition']) { $Validation.HttpDisposition } else { $null }
    }
}

function Get-ProxyListenerValidation {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [pscustomobject]$Candidate,
        [int]$TimeoutMilliseconds = 1500,
        [switch]$AllowUnknownOwner,
        [switch]$RequireOwnerPath,
        [string]$ConnectTarget = 'www.googleapis.com:443'
    )

    if ($RequireOwnerPath -and $AllowUnknownOwner) { throw 'RequireOwnerPath conflicts with AllowUnknownOwner.' }
    $TimeoutMilliseconds = Assert-ProxyTimeoutMilliseconds -TimeoutMilliseconds $TimeoutMilliseconds
    $base = [ordered]@{
        Ok = $false
        Protocol = $Candidate.Uri.Scheme
        TransportScheme = $Candidate.Uri.Scheme
        ProtocolCode = $null
        ProtocolStatusCode = $null
        ProbeSummary = $null
        Detail = ''
        Reason = ''
        OwnerProcessName = $null
        OwnerProcessId = $null
        OwnerExecutablePath = $null
        OwnerPathVerified = $false
        OwnerReason = $null
        ListenerCount = 0
        ListenerAddresses = @()
        Port = $Candidate.Port
    }
    if (-not (Test-IsLocalProxyHost -HostName $Candidate.Uri.Host)) {
        $base.Reason = 'non_local_host'
        $base.Detail = 'Local listener validation only accepts loopback hosts.'
        return [pscustomobject]$base
    }
    $destination = ConvertTo-LocalListenerAddress (ConvertTo-ProxyConnectHost -Uri $Candidate.Uri)
    $wildcard = if ($destination -eq '::1') { '::' } else { '0.0.0.0' }
    try {
        $rows = @(Get-LocalTcpListeners -LocalPort $Candidate.Port)
    } catch {
        $base.Reason = 'listener_api_unavailable'
        $base.Detail = 'TCP listener enumeration failed.'
        return [pscustomobject]$base
    }

    # A service on ::1 is not evidence for a service on 127.0.0.1. Prefer
    # exact binds over a wildcard of the same address family.
    $listeners = @($rows | Where-Object { (ConvertTo-LocalListenerAddress $_.LocalAddress) -eq $destination })
    if (-not $listeners) {
        $listeners = @($rows | Where-Object { $_.LocalAddress -eq $wildcard })
    }
    if (-not $listeners) {
        $base.Reason = 'no_listener'
        $base.Detail = 'No listener was found for the candidate address and port.'
        return [pscustomobject]$base
    }
    $base.ListenerCount = @($listeners).Count
    $base.ListenerAddresses = @($listeners | ForEach-Object { $_.LocalAddress } | Select-Object -Unique)
    $owners = @($listeners | ForEach-Object { $_.OwningProcess } | Select-Object -Unique)
    if ($owners.Count -ne 1) {
        $base.Reason = 'ambiguous_owner'
        $base.Detail = 'Multiple processes own the matching listener.'
        return [pscustomobject]$base
    }
    $ownerEvidence = Get-ProxyOwnerEvidence -ProcessId $owners[0]
    $base.OwnerReason = $ownerEvidence.Reason
    if (-not $AllowUnknownOwner -and -not $ownerEvidence.Recognized) {
        $base.Reason = 'unrecognized_owner'
        $base.Detail = 'The matching listener does not belong to a recognized proxy process.'
        return [pscustomobject]$base
    }
    if ($RequireOwnerPath -and -not $ownerEvidence.PathMatched) {
        $base.Reason = 'owner_path_required'
        $base.Detail = 'The listener owner must have a readable, matching executable path.'
        return [pscustomobject]$base
    }
    $base.OwnerProcessName = $ownerEvidence.ProcessName
    $base.OwnerProcessId = [int]$owners[0]
    $base.OwnerExecutablePath = $ownerEvidence.ExecutablePath
    $base.OwnerPathVerified = [bool]$ownerEvidence.PathMatched
    $protocol = Test-ProxyProtocol -Candidate $Candidate -TimeoutMilliseconds $TimeoutMilliseconds -ConnectTarget $ConnectTarget
    $base.ProbeSummary = Get-ProxyProbeSummary $protocol
    $base.Ok = [bool]$protocol.Ok
    $base.Reason = if ($protocol.Ok) { 'validated' } else { 'protocol_rejected' }
    $base.Detail = $protocol.Detail
    $base.Protocol = $protocol.Protocol
    $base.TransportScheme = $protocol.TransportScheme
    $base.ProtocolCode = $protocol.Code
    $base.ProtocolStatusCode = $protocol.StatusCode
    return [pscustomobject]$base
}

function Test-ProxyListener {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [pscustomobject]$Candidate,
        [int]$TimeoutMilliseconds = 1500,
        [switch]$AllowUnknownOwner,
        [string]$ConnectTarget = 'www.googleapis.com:443'
    )
    return [bool](Get-ProxyListenerValidation -Candidate $Candidate -TimeoutMilliseconds $TimeoutMilliseconds -AllowUnknownOwner:$AllowUnknownOwner -ConnectTarget $ConnectTarget).Ok
}

function Get-DiscoveryStepTimeout {
    # Scheduling budget: no new attempt may start without enough time for
    # the minimum supported probe. Never round the remaining time upward.
    param($Clock, [int]$Budget, [int]$PerProbe)
    if (-not $Budget) { return $PerProbe }
    $remaining = [long]$Budget - $Clock.ElapsedMilliseconds
    if ($remaining -lt 100) { return 0 }
    return [int][Math]::Min([long]$PerProbe, $remaining)
}

function Get-ProxyDiscoveryReport {
    [CmdletBinding()]
    param(
        [int]$TimeoutMilliseconds = 1500,
        [string]$ConnectTarget = 'www.googleapis.com:443',
        [switch]$AllowUnknownOwner,
        [switch]$RequireOwnerPath,
        [ValidateRange(1, 1024)] [int]$MaxCandidates = 256,
        [AllowEmptyCollection()] [object[]]$Candidates,
        [ValidateSet('All','Environment','Windows','Clash','Listeners')] [string]$DiscoverySource = 'All',
        [ValidateScript({ $_ -eq 0 -or ($_ -ge 100 -and $_ -le 120000) })] [int]$DiscoveryBudgetMilliseconds = 0,
        [Diagnostics.Stopwatch]$DiscoveryClock,
        [hashtable]$Observed = @{}
    )

    $TimeoutMilliseconds = Assert-ProxyTimeoutMilliseconds -TimeoutMilliseconds $TimeoutMilliseconds
    if ($RequireOwnerPath -and $AllowUnknownOwner) { throw 'RequireOwnerPath conflicts with AllowUnknownOwner.' }
    $reportClock = [Diagnostics.Stopwatch]::StartNew()
    if (-not $DiscoveryClock) { $DiscoveryClock = $reportClock }
    $budgetExhausted = $false
    $attempts = New-Object 'System.Collections.Generic.List[object]'
    $sourceError = $null
    if (-not $PSBoundParameters.ContainsKey('Candidates')) {
        try { $candidates = @(Get-ProxyCandidates -DiscoverySource $DiscoverySource) } catch {
            $candidates = @()
            $sourceError = 'Proxy discovery failed.'
        }
    }
    $discoveredCandidateCount = $candidates.Count
    $candidatesTruncated = [bool]($candidates.Count -gt $MaxCandidates)
    if ($candidatesTruncated) { $candidates = @($candidates | Select-Object -First $MaxCandidates) }
    $attemptOrdinal = 0
    foreach ($candidate in $candidates) {
        $attemptOrdinal++
        $attemptClock = [Diagnostics.Stopwatch]::StartNew()
        $identity = Get-ProxyCandidateIdentity -Candidate $candidate
        $reused = $Observed.ContainsKey($identity)
        $stepTimeout = $null
        if (-not $reused) {
            $stepTimeout = Get-DiscoveryStepTimeout $DiscoveryClock $DiscoveryBudgetMilliseconds $TimeoutMilliseconds
            if (-not $stepTimeout) { $budgetExhausted = $true; break }
        }
        $validation = if ($reused) { $Observed[$identity] } else {
            Get-ProxyListenerValidation -Candidate $candidate -TimeoutMilliseconds $stepTimeout -RequireOwnerPath:$RequireOwnerPath -AllowUnknownOwner:$AllowUnknownOwner -ConnectTarget $ConnectTarget
        }
        $attemptClock.Stop()
        [void]$attempts.Add([pscustomobject]@{
            ordinal = $attemptOrdinal
            proxyUrl = ConvertTo-ProxyEndpointDisplay -Uri $candidate.Uri
            identity = $identity
            reusedValidation = $reused
            timeoutMilliseconds = $stepTimeout
            scheme = $candidate.Uri.Scheme
            source = $candidate.Source
            sources = @($candidate.Sources)
            sourceCount = @($candidate.Sources).Count
            port = $candidate.Port
            accepted = [bool]$validation.Ok
            protocol = $validation.Protocol
            transportScheme = $validation.TransportScheme
            protocolCode = $validation.ProtocolCode
            protocolStatusCode = $validation.ProtocolStatusCode
            validationReason = $validation.Reason
            probe = Get-ProxyProbeSummary $validation
            ownerProcessId = $validation.OwnerProcessId
            ownerProcessName = $validation.OwnerProcessName
            ownerPathVerified = $validation.OwnerPathVerified
            listenerCount = $validation.ListenerCount
            elapsedMilliseconds = [int][Math]::Min([int]::MaxValue, $attemptClock.ElapsedMilliseconds)
            validation = $validation
        })
    }
    $reasonCounts = [ordered]@{}
    $acceptedCount = $reusedCount = 0
    foreach ($attempt in $attempts) {
        if ($attempt.accepted) { $acceptedCount++ }
        if ($attempt.reusedValidation) { $reusedCount++ }
        $reason = [string]$attempt.validationReason
        if ($reason) {
            if (-not $reasonCounts.Contains($reason)) { $reasonCounts[$reason] = 0 }
            $reasonCounts[$reason]++
        }
    }
    $protocolCodeCounts = @{}
    foreach ($attempt in $attempts) {
        if ([string]::IsNullOrWhiteSpace([string]$attempt.protocolCode)) { continue }
        $code = [string]$attempt.protocolCode
        if (-not $protocolCodeCounts.ContainsKey($code)) { $protocolCodeCounts[$code] = 0 }
        $protocolCodeCounts[$code]++
    }
    $orderedProtocolCodeCounts = [ordered]@{}
    foreach ($code in ($protocolCodeCounts.Keys | Sort-Object)) { $orderedProtocolCodeCounts[$code] = $protocolCodeCounts[$code] }
    $reportClock.Stop()
    $attemptArray = $attempts.ToArray()
    $rejectedCount = $attemptArray.Length - $acceptedCount
    [pscustomobject]@{
        generatedAtUtc = [DateTime]::UtcNow.ToString('o')
        connectTarget = $ConnectTarget
        timeoutMilliseconds = $TimeoutMilliseconds
        requireOwnerPath = [bool]$RequireOwnerPath
        discoverySource = $DiscoverySource
        candidateLimit = $MaxCandidates
        discoveredCandidateCount = $discoveredCandidateCount
        candidatesTruncated = $candidatesTruncated
        elapsedMilliseconds = [int][Math]::Min([int]::MaxValue, $reportClock.ElapsedMilliseconds)
        candidateCount = $attemptArray.Length
        unattemptedCount = $discoveredCandidateCount - $attemptArray.Length
        discoveryBudgetMilliseconds = $DiscoveryBudgetMilliseconds
        budgetExhausted = $budgetExhausted
        acceptedCount = $acceptedCount
        rejectedCount = $rejectedCount
        hasAcceptedCandidate = [bool]($acceptedCount -gt 0)
        allCandidatesRejected = [bool]($attemptArray.Length -gt 0 -and $rejectedCount -eq $attemptArray.Length)
        allDiscoveredCandidatesRejected = [bool]($discoveredCandidateCount -gt 0 -and $rejectedCount -eq $discoveredCandidateCount)
        protocolCodeCounts = [pscustomobject]$orderedProtocolCodeCounts
        inventoryComplete = [bool](-not $sourceError -and $discoveredCandidateCount -eq $attemptArray.Length)
        stopReason = if ($sourceError) { 'source_error' } elseif ($budgetExhausted) { 'budget' } elseif ($candidatesTruncated) { 'candidate_limit' } else { 'complete' }
        reusedCount = $reusedCount
        newValidationCount = $attemptArray.Length - $reusedCount
        skippedByLimit = $discoveredCandidateCount - $candidates.Count
        skippedByBudget = $candidates.Count - $attemptArray.Length
        validationReasonCounts = [pscustomobject]$reasonCounts
        sourceError = $sourceError
        attempts = $attemptArray
    }
}

function Resolve-LocalProxy {
    [CmdletBinding()]
    param(
        [string]$Proxy = 'Auto',
        [switch]$AllowRemoteProxy,
        [int]$TimeoutMilliseconds = 1500,
        [string]$ConnectTarget = 'www.googleapis.com:443',
        [switch]$AsResult,
        [switch]$RequireOwnerPath,
        [switch]$IncludeDiscoveryReport,
        [ValidateSet('All','Environment','Windows','Clash','Listeners')] [string]$DiscoverySource = 'All',
        [ValidateScript({ $_ -eq 0 -or ($_ -ge 100 -and $_ -le 120000) })] [int]$DiscoveryBudgetMilliseconds = 0,
        [ValidateRange(1, 1024)] [int]$DiscoveryMaxCandidates = 256
    )

    $probe = @{
        TimeoutMilliseconds = Assert-ProxyTimeoutMilliseconds $TimeoutMilliseconds
        ConnectTarget = ConvertTo-ProxyProbeTarget $ConnectTarget
    }
    $result = [pscustomobject]@{
        Candidate = $null
        Validation = $null
        ValidationMode = 'listener_and_protocol'
        Error = $null
        DiscoveryReport = $null
        SelectionAttempts = 0
        CandidateLimitReached = $false
        BudgetExhausted = $false
    }
    $observed = @{}
    $discoveryClock = $null
    $explicit = $Proxy -ne 'Auto'
    if ($explicit) {
        Assert-LauncherOwnerPolicy $Proxy $RequireOwnerPath $AllowRemoteProxy
        $uri = ConvertTo-ProxyUri -Proxy $Proxy -AllowRemote:$AllowRemoteProxy
        $candidate = [pscustomobject]@{ Uri = $uri; Source = 'Explicit -Proxy'; Sources = @('Explicit -Proxy'); Port = $uri.Port }
        if ($AllowRemoteProxy) {
            # This is a protocol observation, not proof of a local owner.
            $result.ValidationMode = 'protocol_only'
            $validation = Test-ProxyProtocol -Candidate $candidate @probe
            if (-not $validation.Ok) {
                $result.Error = "Remote proxy protocol validation failed [$($validation.Code)]: $($validation.Detail)"
            }
        } else {
            $validation = Get-ProxyListenerValidation -Candidate $candidate -RequireOwnerPath:$RequireOwnerPath @probe
            $observed[(Get-ProxyCandidateIdentity $candidate)] = $validation
            if (-not $validation.Ok) {
                if ($validation.Reason -eq 'protocol_rejected') {
                    $result.Error = "Proxy protocol validation failed [$($validation.ProtocolCode)]: $($validation.Detail)"
                } else {
                    $result.Error = "Proxy listener validation failed [$($validation.Reason)]: $($validation.Detail)"
                }
            }
        }
        $result.Validation = $validation
        if ($validation.Ok) { $result.Candidate = $candidate }
    } else {
        $discoveryClock = [Diagnostics.Stopwatch]::StartNew()
        $candidates = @(Get-ProxyCandidates -DiscoverySource $DiscoverySource)
        foreach ($candidate in $candidates) {
            if ($result.SelectionAttempts -ge $DiscoveryMaxCandidates) {
                $result.CandidateLimitReached = $true
                break
            }
            $step = Get-DiscoveryStepTimeout $discoveryClock $DiscoveryBudgetMilliseconds $TimeoutMilliseconds
            if (-not $step) { $result.BudgetExhausted = $true; break }
            $result.SelectionAttempts++
            $validation = Get-ProxyListenerValidation -Candidate $candidate -RequireOwnerPath:$RequireOwnerPath -TimeoutMilliseconds $step -ConnectTarget $probe.ConnectTarget
            $observed[(Get-ProxyCandidateIdentity $candidate)] = $validation
            if ($validation.Ok) {
                $result.Candidate = $candidate
                $result.Validation = $validation
                break
            }
        }
        if ($result.BudgetExhausted) {
            $result.Error = 'Discovery budget exhausted. Select a source or increase DiscoveryBudgetMilliseconds.'
        } elseif ($result.CandidateLimitReached) {
            $result.Error = 'DiscoveryMaxCandidates reached before a verified proxy was found. Select a source or increase the candidate limit.'
        } elseif (-not $result.Candidate) {
            $result.Error = 'No verified local proxy listener found. Start Clash/v2rayN/Mihomo and retry, or pass -Proxy explicitly.'
        }
    }

    if ($IncludeDiscoveryReport) {
        # Only reuse observations from this call with the same budget/target.
        # Protocol-only checks must never stand in for local owner checks.
        $reportOptions = @{ RequireOwnerPath = [bool]$RequireOwnerPath; DiscoveryClock = $discoveryClock; DiscoveryBudgetMilliseconds = $DiscoveryBudgetMilliseconds; DiscoverySource = $DiscoverySource; Observed = $observed; MaxCandidates = $DiscoveryMaxCandidates }
        if (-not $explicit) { $reportOptions.Candidates = $candidates }
        try { $result.DiscoveryReport = Get-ProxyDiscoveryReport @probe @reportOptions }
        catch { $result.DiscoveryReport = [pscustomobject]@{ error = 'Proxy discovery report failed.'; attempts = @() } }
    }
    if ($AsResult) { return $result }
    if ($result.Error) { throw $result.Error }
    return $result.Candidate
}

function ConvertFrom-BypassTokens {
    param([AllowEmptyCollection()] [string[]]$Values, [switch]$FromWindows)
    foreach ($value in $Values) {
        foreach ($part in ([string]$value -split '[,;]')) {
            # Check before trimming: a newline after a token is not padding.
            if ($part -match '[\x00-\x08\x0a-\x1f\x7f-\x9f\u2028\u2029]') { continue }
            $token = $part.Trim()
            if (-not $token -or $token.Contains([char]9)) { continue }
            if ($FromWindows -and $token -ieq '<local>') { 'localhost'; continue }
            $token
        }
    }
}

function ConvertFrom-WindowsProxyOverride {
    [CmdletBinding()]
    param([AllowEmptyString()] [string]$Value = '')
    ConvertFrom-BypassTokens -Values @($Value) -FromWindows
}

function Get-WindowsProxyBypassValue {
    try {
        $settings = Get-ItemProperty -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' -ErrorAction Stop
    } catch { return @() }
    if (-not $settings) { return @() }
    $override = if ($settings.PSObject.Properties['ProxyOverride'] -and $settings.ProxyOverride -is [string]) {
        [string]$settings.ProxyOverride
    } else {
        ''
    }
    return @(ConvertFrom-WindowsProxyOverride -Value $override | Select-Object -Unique)
}

function ConvertFrom-NoProxyValue {
    [CmdletBinding()]
    param([AllowEmptyCollection()] [string[]]$Values = @())

    ConvertFrom-BypassTokens -Values $Values
}

function ConvertTo-DeterministicNoProxyTokens {
    [CmdletBinding()]
    param([AllowEmptyCollection()] [string[]]$Values = @())

    $tokens = [Collections.Generic.SortedDictionary[string,string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($value in (ConvertFrom-NoProxyValue -Values $Values)) {
        if (-not $tokens.ContainsKey($value) -or [StringComparer]::Ordinal.Compare($value, $tokens[$value]) -lt 0) {
            $tokens[$value] = $value
        }
    }
    return $tokens.Values
}

function ConvertTo-AdditionalNoProxy {
    param([AllowEmptyString()] [string]$Value = '')
    if (-not $Value) { return '' }
    if ($Value.Length -gt 8192 -or $Value -match '[\x00-\x1f\x7f-\x9f\u2028\u2029"@\\]|://') {
        throw 'Configuration field AdditionalNoProxy must be a host list up to 8192 characters without credentials or control characters.'
    }
    $tokens = @(ConvertTo-DeterministicNoProxyTokens -Values @($Value))
    if (-not $tokens.Count -or @($tokens -match '\s').Count) {
        throw 'Configuration field AdditionalNoProxy must contain bypass tokens without internal whitespace.'
    }
    return $tokens -join ','
}

function Get-LauncherNoProxyBudget {
    param([AllowEmptyCollection()] [string[]]$Tokens)
    # A launcher policy on one variable, not a limit on the whole Unicode
    # environment block. Never truncate bypass rules to fit the budget.
    $limit = 32766
    $units = [long][Math]::Max(0, $Tokens.Count - 1)
    foreach ($token in $Tokens) { $units += $token.Length }
    [pscustomobject]@{ units=$units; limit=$limit; fits=($units -le $limit) }
}

function Get-InheritedNoProxyValue {
    [Environment]::GetEnvironmentVariable('NO_PROXY', 'Process')
}

function Get-ProcessNoProxyValue {
    param(
        [switch]$AsSummary,
        [string]$AdditionalNoProxy = '',
        [ValidateSet('All','Process','Windows','None')] [string]$NoProxySource = 'All'
    )
    $extra = ConvertTo-AdditionalNoProxy $AdditionalNoProxy
    $processTokens = $windowsTokens = @()
    if ($NoProxySource -in 'All','Process') {
        $existing = Get-InheritedNoProxyValue
        $processTokens = @(ConvertTo-DeterministicNoProxyTokens -Values @([string]$existing))
    }
    if ($NoProxySource -in 'All','Windows') {
        $windowsTokens = @(ConvertTo-DeterministicNoProxyTokens -Values @(Get-WindowsProxyBypassValue))
    }
    $values = @('localhost', '127.0.0.1', '::1') + $processTokens + $windowsTokens + @($extra)
    $tokens = @(ConvertTo-DeterministicNoProxyTokens -Values $values)
    $budget = Get-LauncherNoProxyBudget $tokens
    if (-not $AsSummary) {
        if (-not $budget.fits) { throw 'Merged NO_PROXY exceeds the launcher limit of 32766 UTF-16 units.' }
        return ($tokens -join ',')
    }
    [pscustomobject]@{
        source = $NoProxySource
        valueUnits = $budget.units
        valueLimit = $budget.limit
        withinLimit = $budget.fits
        count = $tokens.Count
        inheritedCount = $processTokens.Count
        windowsCount = $windowsTokens.Count
        additionalCount = @(ConvertFrom-NoProxyValue @($extra)).Count
        hasWildcard = $tokens -ccontains '*'
        hasLocalhost = $tokens -contains 'localhost'
        hasLoopbackIpv4 = $tokens -contains '127.0.0.1'
        hasLoopbackIpv6 = $tokens -contains '::1'
    }
}

function ConvertTo-WindowsCommandLineArgument {
    [CmdletBinding()]
    param([AllowEmptyString()] [string]$Value)

    if ($Value -notmatch '[\s"]' -and $Value.Length -gt 0) { return $Value }
    $builder = [Text.StringBuilder]::new()
    [void]$builder.Append('"')
    $slashes = 0
    foreach ($character in $Value.ToCharArray()) {
        if ($character -eq '\') {
            $slashes++
            continue
        }
        if ($character -eq '"') {
            [void]$builder.Append(('\' * (($slashes * 2) + 1)))
            [void]$builder.Append('"')
            $slashes = 0
            continue
        }
        if ($slashes) { [void]$builder.Append(('\' * $slashes)); $slashes = 0 }
        [void]$builder.Append($character)
    }
    if ($slashes) { [void]$builder.Append(('\' * ($slashes * 2))) }
    [void]$builder.Append('"')
    return $builder.ToString()
}

function Join-WindowsCommandLineArguments {
    [CmdletBinding()]
    param([AllowEmptyCollection()] [string[]]$ArgumentList = @())
    return (($ArgumentList | ForEach-Object { ConvertTo-WindowsCommandLineArgument $_ }) -join ' ')
}

function Get-ShortcutBackupFiles {
    param([Parameter(Mandatory)] [string]$TargetPath)
    $directory = [IO.Path]::GetDirectoryName($TargetPath)
    $base = [IO.Path]::GetFileName($TargetPath)
    $pattern = '^'+[regex]::Escape($base)+'\.bak(?:\.(?<n>[1-9][0-9]{0,2}|1000))?\z'
    $index = [Collections.Generic.SortedDictionary[int,string]]::new()
    foreach ($file in (Get-ChildItem -LiteralPath $directory -Force -File -ErrorAction Stop)) {
        if ($file.Name -notmatch $pattern -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) { continue }
        $index[[int]$Matches['n']] = $file.FullName
    }
    return $index.Values
}

function Get-ShortcutBackupRecord {
    param(
        [Parameter(Mandatory)] [string]$TargetPath,
        [Parameter(Mandatory)] [ValidateRange(0,1000)] [int]$Index
    )
    $path = $TargetPath + '.bak'
    if ($Index) { $path += '.' + $Index.ToString([Globalization.CultureInfo]::InvariantCulture) }
    $record = [pscustomobject]@{
        index = $Index
        path = $path
        state = 'unreadable'
        bytes = $null
        lastWriteTimeUtc = $null
        sha256 = $null
    }
    try {
        $item = Get-Item -LiteralPath $path -Force -ErrorAction Stop
        if ($item -isnot [IO.FileInfo] -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            $record.state = 'not_regular'
            return $record
        }
        $stream = $item.OpenRead()
        try {
            $record.bytes = $stream.Length
            $record.lastWriteTimeUtc = $item.LastWriteTimeUtc.ToString('o')
            if ($stream.Length -eq 0) { $record.state = 'empty' }
            elseif ($stream.Length -gt 1MB) { $record.state = 'too_large' }
            else {
                $record.sha256 = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash.ToLowerInvariant()
                $record.state = 'readable'
            }
        } finally { $stream.Dispose() }
    } catch [System.Management.Automation.ItemNotFoundException] { $record.state = 'missing' }
    catch { $record.state = 'unreadable' }
    return $record
}

function Get-UniqueBackupPath {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [string]$TargetPath)

    $candidate = "$TargetPath.bak"
    if (-not (Test-Path -LiteralPath $candidate)) { return $candidate }
    for ($index = 1; $index -le 1000; $index++) {
        $candidate = "$TargetPath.bak.$index"
        if (-not (Test-Path -LiteralPath $candidate)) { return $candidate }
    }
    throw "Unable to allocate a non-overwriting backup path for $TargetPath."
}

function Get-DesktopShortcutPath {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [string]$ShortcutName, [string]$ShortcutDirectory = '')

    # A Windows leaf name only. COM/LPT superscript digits are DOS devices,
    # too. Never let a shortcut name select a different directory.
    if ([string]::IsNullOrWhiteSpace($ShortcutName) -or $ShortcutName.Length -gt 255 -or
        $ShortcutName -notmatch '\.lnk\z' -or $ShortcutName -match '[\\/<>:"|?*\x00-\x1f\x7f]' -or
        $ShortcutName -match '^(?:CON|PRN|AUX|NUL|(?:COM|LPT)[1-9\u00b9\u00b2\u00b3]) *(?:\.|\z)' -or
        -not [IO.Path]::GetFileNameWithoutExtension($ShortcutName).Trim(' ','.')) {
        throw 'ShortcutName must be a relative .lnk filename without path separators or invalid Windows filename characters.'
    }
    $directory = [Environment]::GetFolderPath('Desktop')
    if ($ShortcutDirectory) {
        try {
            $folder = Get-Item -LiteralPath $ShortcutDirectory -Force -ErrorAction Stop
            if ($folder -isnot [IO.DirectoryInfo]) { throw 'Expected folder.' }
            $directory = $folder.FullName
        } catch { throw 'ShortcutDirectory must be an existing filesystem directory.' }
    }
    if (-not $directory) { throw 'Desktop directory unavailable. Pass -ShortcutDirectory.' }
    return [IO.Path]::Combine($directory,$ShortcutName)
}

function Test-ShortcutProfileName {
    param([string]$Path)
    # Only a normalized, drive-qualified JSON file can be pinned by the
    # installer. Ownership checks must also work after it has been removed.
    if (-not $Path -or $Path.Length -gt 32767 -or $Path -match '[\x00-\x1f\x7f"<>|?*/%]') { return $false }
    if ($Path -notmatch '\A[A-Za-z]:\\(?:[^\\:]+\\)*[^\\:]+\.json\z') { return $false }
    foreach ($part in $Path.Substring(3).Split('\')) {
        if ($part.EndsWith('.') -or $part.EndsWith(' ')) { return $false }
    }
    return $true
}


function Get-AutoShortcutArguments {
    param(
        [Parameter(Mandatory)] [string]$Launcher,
        [string]$AppPath = '',
        [string]$ConfigPath = ''
    )

    $tokens = @('-NoLogo', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Launcher)
    if ($ConfigPath) {
        if (-not (Test-ShortcutProfileName $ConfigPath)) { throw 'Shortcut profile must be a local absolute JSON path.' }
        # Do not add -Proxy Auto: an explicitly selected profile controls it.
        $tokens += @('-ConfigPath', $ConfigPath)
    } else { $tokens += @('-Proxy', 'Auto') }
    if ($AppPath) { $tokens += @('-AppPath', $AppPath) }
    return Join-WindowsCommandLineArguments -ArgumentList $tokens
}

function Get-AutoShortcutOwnership {
    param([Parameter(Mandatory)]$Shortcut, [Parameter(Mandatory)][string]$Launcher)
    $decision = [pscustomobject]@{ owned = $false; reason = 'unreadable'; appPathPinned = $false; configPathPinned = $false }
    try {
        $targetPath = [string]$Shortcut.TargetPath
        $actual = [string]$Shortcut.Arguments
    } catch { return $decision }
    $expectedTarget = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $comparison = [StringComparison]::OrdinalIgnoreCase
    if (-not $expectedTarget.Equals($targetPath,$comparison)) { $decision.reason = 'different_target'; return $decision }
    $tokens = @(Split-WindowsArgumentText $actual)
    if ($tokens.Count -in 8,10 -and $tokens[6] -ieq '-ConfigPath') {
        $decision.reason = 'different_arguments'
        if (-not (Test-ShortcutProfileName $tokens[7])) { $decision.reason = 'invalid_profile_path'; return $decision }
        $pin = ''
        if ($tokens.Count -eq 10) {
            if ($tokens[8] -ine '-AppPath') { return $decision }
            $pin = $tokens[9]
            if (-not (Test-AntigravityExecutableName $pin)) { $decision.reason = 'invalid_app_path'; return $decision }
        }
        $line = Get-AutoShortcutArguments -Launcher $Launcher -AppPath $pin -ConfigPath $tokens[7]
        if (-not $actual.Equals($line,$comparison)) { return $decision }
        $decision.configPathPinned = $true
        $decision.appPathPinned = [bool]$pin
        $decision.owned = $true
        $decision.reason = 'launcher_match'
        return $decision
    }
    $expected = Get-AutoShortcutArguments -Launcher $Launcher
    if (-not $actual.Equals($expected,$comparison)) {
        $decision.reason = 'different_arguments'
        $prefix = $expected + ' -AppPath '
        if (-not $actual.StartsWith($prefix,$comparison)) { return $decision }
        $path = $actual.Substring($prefix.Length).Trim('"')
        if (-not (Test-AntigravityExecutableName $path)) { $decision.reason = 'invalid_app_path'; return $decision }
        $roundTrip = Get-AutoShortcutArguments -Launcher $Launcher -AppPath $path
        if (-not $actual.Equals($roundTrip,$comparison)) { return $decision }
        $decision.appPathPinned = $true
    }
    $decision.owned = $true
    $decision.reason = 'launcher_match'
    return $decision
}

function Test-AutoShortcutOwnership {
    param([Parameter(Mandatory)]$Shortcut, [Parameter(Mandatory)][string]$Launcher)
    return (Get-AutoShortcutOwnership -Shortcut $Shortcut -Launcher $Launcher).owned
}
# A deliberately small, anchored lexer for the launcher's JSON subset. A
# token must start at the current offset. In particular neither comments nor
# PowerShell's single-quote extension can silently change meaning across hosts.
$script:LauncherJsonToken = [regex]::new(
    '\G[ \t\r\n]*(?<token>"(?>(?:[^"\\\x00-\x1f]+|\\(?:["\\/bfnrt]|u[0-9a-fA-F]{4}))*)"|-?(?:0|[1-9][0-9]*)|true|false|null|[{}\[\]:,])[ \t\r\n]*',
    [Text.RegularExpressions.RegexOptions]::CultureInvariant, [TimeSpan]::FromSeconds(2))

function Read-LauncherJsonToken {
    param([string]$Text, [ref]$Offset)

    $match = $script:LauncherJsonToken.Match($Text, $Offset.Value)
    if (-not $match.Success) { throw 'Invalid JSON token.' }
    $Offset.Value += $match.Length
    return $match.Groups['token'].Value
}

function ConvertFrom-LauncherJsonString {
    param([string]$Token)

    if (-not $Token.StartsWith('"')) { throw 'Expected a JSON string.' }
    # The lexer has already restricted the escape alphabet to JSON escapes.
    $value = [regex]::Unescape($Token.Substring(1, $Token.Length - 2))
    $null = [Text.UTF8Encoding]::new($false, $true).GetByteCount($value)
    return $value
}

function Read-LauncherStringArray {
    # Called just after the '[' token. Consume exactly through its matching ']'.
    param([string]$Text, [ref]$Offset)
    $values = [Collections.Generic.List[string]]::new()
    $token = Read-LauncherJsonToken $Text $Offset
    if ($token -ne ']') {
        while ($true) {
            $values.Add((ConvertFrom-LauncherJsonString $token))
            $next = Read-LauncherJsonToken $Text $Offset
            if ($next -eq ']') { break }
            if ($next -ne ',') { throw 'Expected a comma.' }
            $token = Read-LauncherJsonToken $Text $Offset
        }
    }
    return ,$values.ToArray()
}

function ConvertFrom-LauncherArgumentsJson {
    [CmdletBinding()]
    param([AllowEmptyString()] [string]$Json = '')

    $invalid = 'ArgumentsJson must be a JSON array of strings.'
    if ($Json.Length -gt 1048576 -or [string]::IsNullOrWhiteSpace($Json)) { throw $invalid }
    $offset = 0
    try {
        if ((Read-LauncherJsonToken $Json ([ref]$offset)) -ne '[') { throw $invalid }
        $values = Read-LauncherStringArray $Json ([ref]$offset)
        if ($offset -ne $Json.Length) { throw $invalid }
    } catch { throw $invalid }
    foreach ($value in $values) {
        if ($value.IndexOf([char]0) -ge 0) { throw 'ArgumentsJson must not contain NUL characters.' }
    }
    return $values
}

function Split-WindowsArgumentText {
    [CmdletBinding()]
    param([AllowEmptyString()] [string]$Text = '')

    # This is the argument tail, not argv[0]. Only spaces and tabs outside
    # quotes split tokens. A run of slashes is special only before a quote.
    $token = [Text.StringBuilder]::new()
    $quoted = $false
    $started = $false
    $slashes = 0
    for ($i = 0; $i -lt $Text.Length; $i++) {
        $c = $Text[$i]
        if ($c -eq '\') { $slashes++; $started = $true; continue }
        if ($c -eq '"') {
            $started = $true
            if ($slashes -gt 1) { [void]$token.Append([char]'\', ($slashes -shr 1)) }
            if ($slashes % 2) { [void]$token.Append('"') }
            elseif ($quoted -and $i + 1 -lt $Text.Length -and $Text[$i + 1] -eq '"') {
                [void]$token.Append('"')
                $i++
            } else { $quoted = -not $quoted }
            $slashes = 0
            continue
        }
        if ($slashes) { [void]$token.Append([char]'\', $slashes); $slashes = 0 }
        if (-not $quoted -and ($c -eq ' ' -or $c -eq [char]9)) {
            if ($started) { $token.ToString(); [void]$token.Clear(); $started = $false }
        } else {
            $started = $true
            [void]$token.Append($c)
        }
    }
    if ($slashes) { [void]$token.Append([char]'\', $slashes) }
    if ($started) { $token.ToString() }
}

function Get-LauncherArgumentPlan {
    param([AllowEmptyString()] [string]$Arguments = '',
          [AllowNull()] [AllowEmptyCollection()] [string[]]$ArgumentList,
          [bool]$UseChromiumProxy = $true)
    $mode = 'none'
    $tokens = @()
    if ($Arguments -and $null -ne $ArgumentList) { throw 'Pass either Arguments or ArgumentList, not both.' }
    if ($null -ne $ArgumentList) {
        $tokens = $ArgumentList
        $mode = 'list'
    } elseif ($Arguments) {
        $tokens = @(Split-WindowsArgumentText $Arguments)
        $mode = 'raw'
    }
    $directMode = $false
    $hasPac = $false
    $autoDetect = $false
    $server = $bypass = 0
    $end = $false
    foreach ($token in $tokens) {
        if ($token -ceq '--') { $end = $true; break }
        if ($token -match '^--proxy-auto-detect(?:=|\z)') { $autoDetect = $true }
        if ($token -match '^--proxy-pac-url(?:=|\z)') { $hasPac = $true }
        if ($token -match '^--no-proxy-server(?:=|\z)') { $directMode = $true }
        if ($token -match '^--proxy-server(?:=|\z)') { $server++ }
        if ($token -match '^--proxy-bypass-list(?:=|\z)') { $bypass++ }
    }
    [pscustomobject]@{
        mode = $mode
        count = $tokens.Count
        serverSwitches = $server
        bypassSwitches = $bypass
        directMode = $directMode
        hasPac = $hasPac
        autoDetect = $autoDetect
        hasTerminator = $end
        injectServer = [bool]($UseChromiumProxy -and $server -eq 0)
        injectBypass = [bool]($UseChromiumProxy -and $bypass -eq 0)
    }
}

function Get-LauncherCommandLength {
    param([string]$AppPath, [string]$Arguments)
    # ProcessStartInfo wraps FileName in quotes when UseShellExecute is false.
    $units = $AppPath.Length + 3
    if ($Arguments.Length) { $units += 1 + $Arguments.Length }
    return $units
}

# Pure rendering step shared by offline previews and actual process startup.
# The returned command line is private; only pass counts and flags to users.
function New-LauncherCommandPlan {
    param(
        [string]$AppPath = '',
        [string]$ProxyUrl = '',
        [string]$Arguments = '',
        [AllowEmptyCollection()] [string[]]$ArgumentList = @(),
        [string]$ChromiumBypassList = 'localhost;127.0.0.1;::1',
        [switch]$UseChromiumProxy
    )

    if ($null -eq $ArgumentList) { $ArgumentList = @() }
    if ($Arguments -and $ArgumentList.Count) { throw 'Pass either Arguments or ArgumentList, not both.' }
    $tooLong = 'Arguments must fit within the Windows command line limit of 32767 UTF-16 units.'
    if ($Arguments.Length -gt 32767 -or $ArgumentList.Count -gt 16384) { throw $tooLong }
    if ($ArgumentList.Count) {
        $minimum = $ArgumentList.Count - 1
        foreach ($part in $ArgumentList) {
            $minimum += ([string]$part).Length
            if ($minimum -gt 32767) { throw $tooLong }
        }
        $plan = Get-LauncherArgumentPlan -ArgumentList $ArgumentList -UseChromiumProxy $UseChromiumProxy
        $Arguments = Join-WindowsCommandLineArguments -ArgumentList $ArgumentList
    } else {
        $plan = Get-LauncherArgumentPlan -Arguments $Arguments -UseChromiumProxy $UseChromiumProxy
    }
    if ($Arguments.IndexOf([char]0) -ge 0) { throw 'Arguments must not contain NUL characters.' }

    # Preserve the raw tail. Trim() also strips Unicode whitespace that
    # Windows treats as data, and spaces inside an unmatched final quote.
    $parts = [Collections.Generic.List[string]]::new()
    if ($plan.injectBypass) {
        $parts.Add((ConvertTo-WindowsCommandLineArgument -Value "--proxy-bypass-list=$ChromiumBypassList"))
    }
    if ($plan.injectServer) {
        $parts.Add((ConvertTo-WindowsCommandLineArgument -Value "--proxy-server=$ProxyUrl"))
    }
    if ($Arguments.Length) { $parts.Add($Arguments) }
    $tail = $parts -join ' '
    $length = Get-LauncherCommandLength $AppPath $tail
    if ($length -gt 32767) { throw $tooLong }
    [pscustomobject]@{
        tail = $tail
        options = $plan
        minimumUnits = $length
        complete = [bool]($AppPath -and ($ProxyUrl -or -not $plan.injectServer))
    }
}

function New-AntigravityStartInfo {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$AppPath,
        [Parameter(Mandatory)] [string]$ProxyUrl,
        [string]$Arguments = '',
        [AllowEmptyCollection()] [string[]]$ArgumentList = @(),
        [string]$ChromiumBypassList = 'localhost;127.0.0.1;::1',
        [switch]$UseChromiumProxy,
        [string]$AdditionalNoProxy = '',
        [ValidateSet('All','Process','Windows','None')] [string]$NoProxySource = 'All'
    )

    $command = New-LauncherCommandPlan -AppPath $AppPath -ProxyUrl $ProxyUrl -Arguments $Arguments -ArgumentList $ArgumentList -UseChromiumProxy:$UseChromiumProxy -ChromiumBypassList $ChromiumBypassList
    $psi = [System.Diagnostics.ProcessStartInfo]::new()
    $psi.FileName = $AppPath
    $psi.WorkingDirectory = [IO.Path]::GetDirectoryName($AppPath)
    $psi.Arguments = $command.tail
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    foreach ($name in 'HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY', 'http_proxy', 'https_proxy', 'all_proxy') {
        $psi.EnvironmentVariables[$name] = $ProxyUrl
    }
    $noProxy = Get-ProcessNoProxyValue -NoProxySource $NoProxySource -AdditionalNoProxy $AdditionalNoProxy
    $psi.EnvironmentVariables['NO_PROXY'] = $noProxy
    $psi.EnvironmentVariables['no_proxy'] = $noProxy
    return $psi
}

function Wait-AntigravityStartup {
    [CmdletBinding()]
    param([Parameter(Mandatory)]$Started, [ValidateRange(1,300)] [int]$TimeoutSeconds = 20, [switch]$SkipWindowCheck)

    # Inspect the process handle we launched, not another process with the
    # same name or a recycled PID. Wall clock corrections must not reset the wait.
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $limit = $TimeoutSeconds * 1000
    $observations = 0
    do {
        $observations++
        try {
            $Started.Refresh()
            $processId = $Started.Id
            $exited = $Started.HasExited
            if ($exited) { $exitCode = $Started.ExitCode }
            $window = -not $exited -and -not $SkipWindowCheck -and $Started.MainWindowHandle -ne [IntPtr]::Zero
        } catch { throw 'Antigravity startup observation failed.' }
        if ($exited) { throw "Antigravity exited during startup (PID $processId, code $exitCode)." }
        if ($SkipWindowCheck -or $window) {
            return [pscustomobject]@{
                processId = $processId
                windowCheck = if ($SkipWindowCheck) { 'skipped' } else { 'visible' }
                observations = $observations
                elapsedMilliseconds = [int]$clock.ElapsedMilliseconds
            }
        }
        $remaining = $limit - $clock.ElapsedMilliseconds
        if ($remaining -le 0) { break }
        Start-Sleep -Milliseconds ([int][Math]::Min([long]250,$remaining))
    } while ($clock.ElapsedMilliseconds -lt $limit)
    throw "Antigravity did not create a visible window within $TimeoutSeconds seconds (PID $processId)."
}

function Start-AntigravityWithProxy {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$AppPath,
        [Parameter(Mandatory)] [string]$ProxyUrl,
        [string]$Arguments = '',
        [AllowEmptyCollection()] [string[]]$ArgumentList = @(),
        [string]$ChromiumBypassList = 'localhost;127.0.0.1;::1',
        [switch]$UseChromiumProxy,
        [string]$AdditionalNoProxy = '',
        [ValidateSet('All','Process','Windows','None')] [string]$NoProxySource = 'All'
    )

    $psi = New-AntigravityStartInfo -AppPath $AppPath -ProxyUrl $ProxyUrl -Arguments $Arguments -ArgumentList $ArgumentList -ChromiumBypassList $ChromiumBypassList -UseChromiumProxy:$UseChromiumProxy -NoProxySource $NoProxySource -AdditionalNoProxy $AdditionalNoProxy
    return [System.Diagnostics.Process]::Start($psi)
}
