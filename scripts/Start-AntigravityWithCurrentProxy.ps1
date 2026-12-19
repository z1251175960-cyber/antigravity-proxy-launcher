[CmdletBinding()]
param(
    [string]$Proxy = 'Auto',
    [string]$AppPath = (Join-Path $env:LOCALAPPDATA 'Programs\Antigravity\Antigravity.exe'),
    [string]$Arguments = '',
    [int]$StartupTimeoutSeconds = 20,
    [switch]$ValidateOnly,
    [switch]$SkipWindowCheck,
    [switch]$AllowRemoteProxy
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')

if ($StartupTimeoutSeconds -lt 1 -or $StartupTimeoutSeconds -gt 300) {
    throw 'StartupTimeoutSeconds must be between 1 and 300.'
}
if (-not (Test-Path -LiteralPath $AppPath -PathType Leaf)) {
    throw "Antigravity.exe not found: $AppPath"
}
$AppPath = (Resolve-Path -LiteralPath $AppPath).Path

if (-not $ValidateOnly -and (Get-Process -Name Antigravity -ErrorAction SilentlyContinue)) {
    throw 'Antigravity is already running. Close it completely and retry. This launcher will not force-close it.'
}

$candidate = Resolve-LocalProxy -Proxy $Proxy -AllowRemoteProxy:$AllowRemoteProxy
$proxyUrl = $candidate.Uri.AbsoluteUri.TrimEnd('/')
Write-Output "PROXY_URL=$proxyUrl"
Write-Output "PROXY_SOURCE=$($candidate.Source); PORT=$($candidate.Port)"

if ($ValidateOnly) {
    return
}

$started = Start-AntigravityWithProxy -AppPath $AppPath -ProxyUrl $proxyUrl -Arguments $Arguments
try {
    $startedId = $started.Id
    $deadline = [DateTime]::UtcNow.AddSeconds($StartupTimeoutSeconds)
    $window = $null
    while ([DateTime]::UtcNow -lt $deadline) {
        $started.Refresh()
        if ($started.HasExited) {
            throw "Antigravity exited during startup (PID $startedId, code $($started.ExitCode))."
        }
        if (-not $SkipWindowCheck) {
            $window = Get-Process -Id $startedId -ErrorAction SilentlyContinue |
                Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
            if ($window) { break }
        } else {
            break
        }
        Start-Sleep -Milliseconds 250
    }
    if (-not $SkipWindowCheck -and -not $window) {
        throw "Antigravity did not create a visible window within $StartupTimeoutSeconds seconds (PID $startedId)."
    }
    Write-Output "ANTIGRAVITY_PID=$startedId; PROCESS_ONLY_PROXY=$proxyUrl"
} finally {
    $started.Dispose()
}
