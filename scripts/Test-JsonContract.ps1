[CmdletBinding()]
param(
    [string]$Root = '',
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
if (-not $Root) { $Root = Split-Path $PSScriptRoot -Parent }
$Root = (Resolve-Path -LiteralPath $Root).Path
$hosts = @(
    (Get-Command powershell.exe -ErrorAction SilentlyContinue).Source,
    (Get-Command pwsh.exe -ErrorAction SilentlyContinue).Source
) | Where-Object { $_ } | Select-Object -Unique
if ($hosts.Count -lt 2) { throw 'Cross-version JSON contract requires both powershell.exe and pwsh.exe.' }

function Invoke-JsonProbe {
    param([string]$HostPath, [string]$ScriptPath, [string[]]$Arguments)
    $lines = @(& $HostPath -NoLogo -NoProfile -ExecutionPolicy Bypass -File $ScriptPath @Arguments 2>$null)
    $exitCode = $LASTEXITCODE
    $raw = $lines -join "`n"
    try { $json = $raw | ConvertFrom-Json -ErrorAction Stop } catch { throw "Host '$HostPath' returned invalid JSON." }
    [pscustomobject]@{ host = $HostPath; exitCode = $exitCode; json = $json }
}

function Get-JsonContractPaths {
    param(
        [AllowNull()]$Value,
        [string]$Path = ''
    )

    if ($null -eq $Value) {
        if ($Path) { return @($Path) }
        return @()
    }
    if ($Value -is [string] -or $Value -is [ValueType]) {
        if ($Path) { return @($Path) }
        return @()
    }
    if ($Value -is [Collections.IEnumerable]) {
        $paths = @()
        if ($Path) { $paths += "$Path[*]" }
        $first = @($Value) | Select-Object -First 1
        if ($null -ne $first) {
            $paths += @(Get-JsonContractPaths -Value $first -Path "$Path[*]")
        }
        return @($paths)
    }
    $paths = @()
    foreach ($property in @($Value.PSObject.Properties | Sort-Object Name)) {
        $childPath = if ($Path) { "$Path.$($property.Name)" } else { [string]$property.Name }
        $paths += $childPath
        $paths += @(Get-JsonContractPaths -Value $property.Value -Path $childPath)
    }
    return @($paths)
}

function Get-ContractShape {
    param([Parameter(Mandatory)]$Probe)
    [pscustomobject]@{
        host = $Probe.host
        exitCode = $Probe.exitCode
        resultSchemaVersion = $Probe.json.resultSchemaVersion
        resultType = $Probe.json.resultType
        properties = @($Probe.json.PSObject.Properties.Name | Sort-Object)
        paths = @(Get-JsonContractPaths -Value $Probe.json | Sort-Object -Unique)
    }
}

$statusScript = Join-Path $Root 'scripts\Get-AntigravityProxyStatus.ps1'
$launcherScript = Join-Path $Root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$statusProbes = @($hosts | ForEach-Object {
    Invoke-JsonProbe -HostPath $_ -ScriptPath $statusScript -Arguments @('-NoConfig', '-Proxy', 'http://127.0.0.1:1', '-SkipAppCheck', '-AsJson')
})
$launcherProbes = @($hosts | ForEach-Object {
    Invoke-JsonProbe -HostPath $_ -ScriptPath $launcherScript -Arguments @('-NoConfig', '-Proxy', 'http://127.0.0.1:1', '-ProxyTimeoutMilliseconds', '100', '-ValidateOnly', '-AsJson')
})

$statusShapes = @($statusProbes | ForEach-Object { Get-ContractShape -Probe $_ })
$launcherShapes = @($launcherProbes | ForEach-Object { Get-ContractShape -Probe $_ })
function Test-SameShape([object[]]$Shapes, [int]$ExpectedExitCode, [string]$ExpectedType) {
    if ($Shapes.Count -ne 2) { return $false }
    $first = $Shapes[0]
    $referencePaths = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
    foreach ($path in @($first.paths)) { [void]$referencePaths.Add([string]$path) }
    foreach ($shape in $Shapes) {
        if ($shape.exitCode -ne $ExpectedExitCode -or $shape.resultSchemaVersion -ne 1 -or $shape.resultType -ne $ExpectedType -or (($shape.properties -join '|') -ne ($first.properties -join '|')) -or @($shape.paths).Count -ne $referencePaths.Count) { return $false }
        $shapePaths = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
        foreach ($path in @($shape.paths)) { [void]$shapePaths.Add([string]$path) }
        foreach ($path in $referencePaths) { if (-not $shapePaths.Contains($path)) { return $false } }
    }
    return $true
}
# Matching each other is not enough if both hosts flatten the same array or
# return the same incorrect failure state.
$statusValuesValid = @($statusProbes | Where-Object {
    $_.json.healthy -ne $false -or $_.json.proxyProtocolOk -ne $false -or
    $_.json.proxyErrorCode -ne 'proxy_listener_invalid' -or
    $_.json.healthCriteria -isnot [array] -or $_.json.healthCriteria.Length -ne 1 -or
    $_.json.healthCriteria[0] -ne 'proxy_protocol' -or
    $_.json.proxySources -isnot [array] -or $_.json.proxySources.Length -ne 0
}).Count -eq 0
$launcherValuesValid = @($launcherProbes | Where-Object { $_.json.errorCode -ne 'proxy_listener_invalid' }).Count -eq 0
. (Join-Path $PSScriptRoot 'LauncherJsonContract.Common.ps1')
$version = [IO.File]::ReadAllText((Join-Path $Root 'VERSION')).Trim()
$offlineChecks = @(
    @{ type='configuration'; tool=$statusScript; params=@('-NoConfig','-ConfigOnly','-FailOn','Invalid','-AsJson') }
    @{ type='configuration_comparison'; tool=$statusScript; params=@('-NoConfig','-ConfigOnly','-CompareConfigPath',(Join-Path $Root 'launcher.example.json'),'-FailOn','Change','-AsJson') }
    @{ type='launch_plan'; tool=$launcherScript; params=@('-NoConfig','-PlanOnly','-AdditionalNoProxy','*','-AsJson') }
)
$offline = @(foreach ($check in $offlineChecks) {
    $values = @($hosts | ForEach-Object {
        Invoke-JsonProbe -HostPath $_ -ScriptPath $check.tool -Arguments $check.params
    })
    $shapes = @($values | ForEach-Object { Get-ContractShape $_ })
    $invalid = @($values | Where-Object { -not (Test-OfflineContractValue $_.json $check.type $version) })
    [pscustomobject]@{
        resultType = $check.type
        hosts = $values.Count
        valid = ($invalid.Count -eq 0 -and (Test-SameShape $shapes 0 $check.type))
    }
})
$offlineValid = ($offline.Count -eq 3 -and @($offline | Where-Object { -not $_.valid }).Count -eq 0)
$result = [pscustomobject]@{
    offline = $offline
    statusValuesValid = $statusValuesValid
    launcherValuesValid = $launcherValuesValid
    valid = [bool]($offlineValid -and $statusValuesValid -and $launcherValuesValid -and (Test-SameShape -Shapes $statusShapes -ExpectedExitCode 0 -ExpectedType 'status') -and (Test-SameShape -Shapes $launcherShapes -ExpectedExitCode 1 -ExpectedType 'error'))
    hosts = @($hosts)
    status = $statusShapes
    launcherError = $launcherShapes
}
if (-not $result.valid) { throw ($result | ConvertTo-Json -Depth 6 -Compress) }
if ($AsJson) { $result | ConvertTo-Json -Depth 6 } else { $result | Format-List }
