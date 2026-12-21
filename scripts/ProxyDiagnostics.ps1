# Loaded by diagnose.ps1 after ProxyLauncher.Common.ps1.
function ConvertTo-DiagnosticEndpoint {
    param([string]$Value)
    $invalid = 'EndpointUrl must be an absolute HTTPS URL without credentials or control characters.'
    # Validate the supplied authority before System.Uri can elide an empty
    # port, interpret a short numeric host, or strip a zone identifier.
    if ($Value.Length -gt 8192 -or $Value -match '[\x00-\x20\x7f-\x9f\u2028\u2029"\\]' -or
        $Value -notmatch '^https://(?<name>\[[0-9a-f:.]+\]|[0-9a-z.-]+)(?::(?<port>[0-9]{1,5}))?(?:[/?#]|\z)') {
        throw $invalid
    }
    $name = $Matches.name
    if (-not $name.StartsWith('[') -and (-not (Test-LauncherHostLabels $name) -or -not (Test-CanonicalHostNumber $name))) {
        throw $invalid
    }
    $endpoint = $null
    if (-not [Uri]::TryCreate($Value, [UriKind]::Absolute, [ref]$endpoint) -or
        $endpoint.Scheme -ne 'https' -or -not $endpoint.Host -or $endpoint.Port -lt 1 -or $endpoint.UserInfo) {
        throw $invalid
    }
    return $endpoint
}

function Get-DiagnosticAuthority {
    param([Uri]$Endpoint)
    # .NET Framework expands IPv6 literals; modern .NET compresses them.
    $name = $Endpoint.DnsSafeHost
    $address = $null
    if ([Net.IPAddress]::TryParse($name,[ref]$address)) { $name = $address.ToString() }
    $authority = if ($name.Contains(':')) { "[$name]" } else { $name }
    if (-not $Endpoint.IsDefaultPort) { $authority += ":$($Endpoint.Port)" }
    [pscustomobject]@{ hostName=$name; url="https://$authority" }
}

function Get-DiagnosticCurlCode {
    param([Nullable[int]]$ExitCode, [string]$HttpStatus)
    if ($null -eq $ExitCode) { return 'client_timeout' }
    if ($ExitCode -eq 0) {
        if ($HttpStatus -cmatch '^[1-5][0-9]{2}\z') { return 'http_response' }
        return 'no_http_status'
    }
    switch ($ExitCode) {
        1 { return 'unsupported_protocol' }
        2 { return 'client_initialization' }
        3 { return 'invalid_url' }
        5 { return 'proxy_dns_failed' }
        6 { return 'endpoint_dns_failed' }
        7 { return 'connect_failed' }
        52 { return 'empty_reply' }
        18 { return 'partial_transfer' }
        23 { return 'client_write_error' }
        26 { return 'client_read_error' }
        28 { return 'request_timeout' }
        35 { return 'tls_handshake_failed' }
        60 { return 'certificate_verification_failed' }
        77 { return 'ca_file_error' }
        55 { return 'send_failed' }
        56 { return 'receive_failed' }
        97 { return 'proxy_handshake_failed' }
        default { return 'curl_failure' }
    }
}

function Get-DiagnosticProbeTarget {
    param([Uri]$Endpoint)
    $name = (Get-DiagnosticAuthority $Endpoint).hostName
    if ($name.Contains(':')) { $name = "[$name]" }
    ConvertTo-ProxyProbeTarget ($name+':'+$Endpoint.Port)
}

function New-DiagnosticEndpointResult {
    param([string]$Label, [string]$Status, [Nullable[int]]$ExitCode)

    $code = $Status.Trim()
    if ($code -notmatch '^(?:[1-5][0-9]{2}|000)$') { $code = '' }
    $reachable = [bool]($ExitCode -eq 0 -and $code -and $code -ne '000')
    [pscustomobject]@{
        label = $Label
        attempted = $true
        elapsedMilliseconds = $null
        state = if ($reachable) { 'reachable' } else { 'failed' }
        code = Get-DiagnosticCurlCode -ExitCode $ExitCode -HttpStatus $code
        ok = $reachable
        httpStatus = $code
        curlExitCode = $ExitCode
    }
}

function New-SkippedDiagnosticRoute {
    param([ValidateSet('direct','proxy')] [string]$Label,
          [ValidateSet('proxy_unavailable','not_requested')] [string]$Reason)
    [pscustomobject]@{
        label = $Label
        attempted = $false
        elapsedMilliseconds = $null
        state = 'skipped'
        code = $Reason
        ok = $false
        httpStatus = ''
        curlExitCode = $null
        detail = if ($Reason -eq 'proxy_unavailable') { 'no verified proxy URL' } else { 'not requested' }
    }
}

function Get-DiagnosticVerdict {
    param($Direct, $Proxied)
    if (-not $Direct.attempted) {
        if (-not $Proxied.attempted) { return 'no_route_attempted' }
        if ($Proxied.ok) { return 'proxy_only_reachable' }
        return 'proxy_only_failed'
    }
    if (-not $Proxied.attempted) {
        if ($Direct.ok) { return 'direct_only_reachable' }
        return 'direct_only_failed'
    }
    if ($Direct.ok -and $Proxied.ok) { return 'both_reachable' }
    if ($Direct.ok) { return 'direct_reachable_proxy_failed' }
    if ($Proxied.ok) { return 'direct_failed_proxy_reachable' }
    return 'both_failed'
}

function Get-DiagnosticProcessSnapshot {
    [CmdletBinding()]
    param([ValidateRange(1,100)] [int]$Limit = 12, [switch]$Skip)
    $result = [pscustomobject]@{
        state = 'skipped'
        truncated = $false
        rows = @()
    }
    if ($Skip) { return $result }
    try {
        $items = @(Get-CimInstance Win32_Process -Filter "Name='Antigravity.exe' OR Name LIKE 'language_server%'" -ErrorAction Stop)
    } catch { $result.state = 'unavailable'; return $result }
    $result.state = 'complete'
    $parents = @{}
    $seen = [Collections.Generic.HashSet[int]]::new()
    foreach ($item in $items) {
        try {
            if ($item.Name -notmatch '^(?:Antigravity|language_server[a-z0-9_.-]*)\.exe\z') { continue }
            $id = 0
            if (-not [int]::TryParse([string]$item.ProcessId, [ref]$id) -or $id -le 0 -or -not $seen.Add($id)) { continue }
            if ($result.rows.Count -ge $Limit) { $result.truncated = $true; break }
            $parentName = '?'
            $parentId = 0
            if ($item.PSObject.Properties['ParentProcessId'] -and
                [int]::TryParse([string]$item.ParentProcessId, [ref]$parentId) -and $parentId -gt 0) {
                if (-not $parents.ContainsKey($parentId)) {
                    $parents[$parentId] = '?'
                    try {
                        $parent = Get-CimInstance Win32_Process -Filter "ProcessId=$parentId" -ErrorAction Stop
                        if ($parent -and $parent.Name -is [string] -and $parent.Name -notmatch '[\x00-\x1f\\/]') { $parents[$parentId] = $parent.Name }
                    } catch { $result.state = 'partial' }
                }
                $parentName = $parents[$parentId]
            }
            $result.rows += [pscustomobject]@{ name = $item.Name; pid = $id; parent = $parentName }
        } catch { $result.state = 'partial' }
    }
    return $result
}

function New-DiagnosticCurlArguments {
    [CmdletBinding()]
    param([string]$ProxyUrl = '', [ValidateRange(1,60)] [int]$TimeoutSeconds = 8,
          [ValidateSet('Post','Head')] [string]$Method = 'Post')

    # -q must be first. Build argv explicitly so an empty proxy or noproxy
    # stays an empty argument on both Windows PowerShell and PowerShell 7.
    $arguments = @('-q','--silent','--globoff','--proto','=https','--output','NUL',
        '--write-out','%{http_code}','--max-time',"$TimeoutSeconds")
    if ($Method -eq 'Head') { $arguments += '--head' }
    else { $arguments += @('--request','POST','--data','x=1') }
    if ($ProxyUrl) {
        $proxyUri = ConvertTo-ProxyUri $ProxyUrl -AllowRemote
        $arguments += @('--noproxy','','--proxy',(ConvertTo-ProxyEndpointDisplay $proxyUri))
    } else {
        $arguments += @('--noproxy','*','--proxy','')
    }
    $arguments += @('--config','-')
    return $arguments
}

function ConvertTo-CurlRequestBytes {
    param([Uri]$Endpoint)
    if (-not $Endpoint -or -not $Endpoint.IsAbsoluteUri) { throw 'EndpointUrl must be an absolute HTTPS URL.' }
    $checked = ConvertTo-DiagnosticEndpoint $Endpoint.OriginalString
    $requestUrl = $checked.GetComponents([UriComponents]::HttpRequestUrl, [UriFormat]::UriEscaped)
    $config = 'url = "' + $requestUrl.Replace('\','\\').Replace('"','\"') + '"' + "`n"
    return ,([Text.Encoding]::UTF8.GetBytes($config))
}

function Invoke-DiagnosticEndpoint {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [Uri]$Endpoint,
        [string]$ProxyUrl = '',
        [ValidateRange(1,60)] [int]$TimeoutSeconds = 8,
        [ValidateSet('Post','Head')] [string]$Method = 'Post'
    )

    $curl = Join-Path $env:WINDIR 'System32\curl.exe'
    if (-not (Test-Path -LiteralPath $curl -PathType Leaf)) { throw 'The Windows curl.exe client was not found.' }
    $label = if ($ProxyUrl) { 'proxy' } else { 'direct' }
    $arguments = @(New-DiagnosticCurlArguments -ProxyUrl $ProxyUrl -TimeoutSeconds $TimeoutSeconds -Method $Method)
    $bytes = ConvertTo-CurlRequestBytes -Endpoint $Endpoint
    $info = [Diagnostics.ProcessStartInfo]::new()
    $info.FileName = $curl
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardInput = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $info.Arguments = Join-WindowsCommandLineArguments -ArgumentList $arguments
    foreach ($key in 'HTTP_PROXY','HTTPS_PROXY','ALL_PROXY','NO_PROXY') { $info.EnvironmentVariables.Remove($key) }

    # The URL is supplied via stdin. Do not publish the command, stderr or body.
    # On .NET Framework the redirected StreamWriter inherits the console
    # input preamble and writes it before we can access BaseStream. curl
    # rejects that BOM as an unknown option. Only switch the UTF-8 encoder
    # around Process.Start, preserving the code page and restoring on error.
    $restoreEncoding = $null
    if ($info.PSObject.Properties['StandardInputEncoding']) {
        $info.StandardInputEncoding = [Text.UTF8Encoding]::new($false)
    } elseif ([Console]::InputEncoding.CodePage -eq 65001 -and [Console]::InputEncoding.GetPreamble().Length) {
        $restoreEncoding = [Console]::InputEncoding
    }
    try {
        if ($restoreEncoding) { [Console]::InputEncoding = [Text.UTF8Encoding]::new($false) }
        $process = [Diagnostics.Process]::Start($info)
    } finally {
        if ($restoreEncoding) { [Console]::InputEncoding = $restoreEncoding }
    }
    try {
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        $process.StandardInput.BaseStream.Write($bytes, 0, $bytes.Length)
        $process.StandardInput.Close()
        if (-not $process.WaitForExit(($TimeoutSeconds + 3) * 1000)) {
            try { $process.Kill() } catch [InvalidOperationException] {}
            return New-DiagnosticEndpointResult -Label $label -Status '' -ExitCode $null
        }
        $null = $stderr.GetAwaiter().GetResult()
        return New-DiagnosticEndpointResult -Label $label -Status $stdout.GetAwaiter().GetResult() -ExitCode $process.ExitCode
    } finally { $process.Dispose() }
}

function Measure-DiagnosticRoute {
    param([Uri]$Endpoint, [string]$ProxyUrl = '', [int]$TimeoutSeconds = 8, [string]$Method = 'Post')
    $clock = [Diagnostics.Stopwatch]::StartNew()
    try {
        $row = Invoke-DiagnosticEndpoint -Endpoint $Endpoint -ProxyUrl $ProxyUrl -TimeoutSeconds $TimeoutSeconds -Method $Method
    } catch {
        # Do not conflate an unavailable client with a remote HTTP failure.
        # The exception may contain a machine-specific filename or URL.
        $row = [pscustomobject]@{
            label = if ($ProxyUrl) { 'proxy' } else { 'direct' }
            attempted = $false
            state = 'unavailable'
            code = 'client_error'
            detail = 'HTTP client execution could not be confirmed'
            ok = $false
            httpStatus = ''
            curlExitCode = $null
            elapsedMilliseconds = $null
        }
    }
    $row.elapsedMilliseconds = [int][Math]::Min([int]::MaxValue,$clock.ElapsedMilliseconds)
    return $row
}

function Get-ShareableDiagnostic {
    param([Parameter(Mandatory)]$Report)
    # Use explicit projections at each nesting level. Adding a field to the
    # full diagnostic must never automatically expand the shared report.
    $routes = @(
        foreach ($route in $Report.endpointResults) {
            [pscustomobject]@{
                label = $route.label
                attempted = $route.attempted
                state = $route.state
                code = $route.code
                httpStatus = $route.httpStatus
                curlExitCode = $route.curlExitCode
                elapsedMilliseconds = $route.elapsedMilliseconds
            }
        }
    )
    [pscustomobject]@{
        resultSchemaVersion = 1
        resultType = 'diagnose_summary'
        version = $Report.version
        requestMethod = $Report.requestMethod
        route = $Report.route
        routeVerdict = $Report.routeVerdict
        proxyDiscoveryErrorCode = $Report.proxyDiscoveryErrorCode
        transport = $Report.selectedProxyTransportScheme
        probeScope = if ($Report.proxyProbe) { $Report.proxyProbe.scope } else { $null }
        endpointResults = $routes
    }
}
