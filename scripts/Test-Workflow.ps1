[CmdletBinding()]
param(
    [string]$WorkflowPath = ''
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
if (-not $WorkflowPath) { $WorkflowPath = Join-Path $root '.github\workflows\windows-tests.yml' }
$text = Read-BoundedTextFile -Path $WorkflowPath -MaxBytes 262144
$required = @(
    'name:',
    'on:',
    'push:',
    'pull_request:',
    'permissions:',
    'contents: read',
    'concurrency:',
    'group: ${{ github.workflow }}-${{ github.ref }}',
    'cancel-in-progress: true',
    'jobs:',
    'powershell-51:',
    'shell: powershell',
    'powershell-7:',
    'shell: pwsh',
    'release-gate:',
    'needs: [powershell-51, powershell-7]',
    'actions/checkout@v4',
    'fetch-depth: 0',
    '-RequireCleanTree',
    './tests/Test-Launcher.ps1'
)
$missing = @($required | Where-Object { $text -notmatch [regex]::Escape($_) })
$requiredJobs = @('powershell-51', 'powershell-7', 'release-gate')
$missingJobs = @($requiredJobs | Where-Object { $text -notmatch "(?m)^\s{2}$([regex]::Escape($_)):\s*$" })
$releaseGateNeedsBoth = $text -match 'needs:\s*\[powershell-51,\s*powershell-7\]'
$concurrencyConfigured = $text -match '(?m)^concurrency:\s*$' -and
    $text -match '(?m)^\s+group:\s*\$\{\{ github\.workflow \}\}-\$\{\{ github\.ref \}\}\s*$' -and
    $text -match '(?m)^\s+cancel-in-progress:\s*true\s*$'
$dynamicShell = $text -match 'shell:\s*\$\{\{'
$unsafeTrigger = $text -match '(?m)^\s*pull_request_target\s*:'
$result = [pscustomobject]@{
    path = $WorkflowPath
    valid = [bool]($missing.Count -eq 0 -and -not $dynamicShell)
    missing = $missing
    requiredJobs = $requiredJobs
    missingJobs = $missingJobs
    releaseGateNeedsBoth = $releaseGateNeedsBoth
    concurrencyConfigured = $concurrencyConfigured
    dynamicShellExpression = $dynamicShell
    unsafeTrigger = $unsafeTrigger
}
if ($unsafeTrigger) { $result.valid = $false }
if ($missingJobs.Count -gt 0 -or -not $releaseGateNeedsBoth -or -not $concurrencyConfigured) { $result.valid = $false }
if (-not $result.valid) { throw ($result | ConvertTo-Json -Depth 4 -Compress) }
$result | ConvertTo-Json -Depth 4
