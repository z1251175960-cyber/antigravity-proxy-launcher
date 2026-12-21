[CmdletBinding()]
param(
    [string]$WorkflowPath = ''
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
if (-not $WorkflowPath) { $WorkflowPath = Join-Path $root '.github\workflows\windows-tests.yml' }
$text = Read-BoundedTextFile -Path $WorkflowPath -MaxBytes 262144
# This is a policy check for this repository's block-style YAML, not a
# general YAML parser. Comments or a different job cannot satisfy a check.
$text = $text -replace '(?m)^[ \t]*#.*$', ''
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
    '-RunBothPowerShell',
    './tests/Test-Launcher.ps1'
)
$missing = @($required | Where-Object { $text -notmatch [regex]::Escape($_) })
$requiredJobs = @('powershell-51', 'powershell-7', 'release-gate')
$jobs = @{}
foreach ($match in [regex]::Matches($text, '(?ms)^  (?<id>[\w-]+):[ \t]*\r?\n(?<body>.*?)(?=^  [\w-]+:|^\S|\z)')) {
    $jobs[$match.Groups['id'].Value] = $match.Groups['body'].Value
}
$missingJobs = @($requiredJobs | Where-Object { -not $jobs.ContainsKey($_) })
$invalidJobs = @(
    foreach ($id in $requiredJobs) {
        $body = [string]$jobs[$id]
        $shell = if ($id -eq 'powershell-51') { 'powershell' } else { 'pwsh' }
        $entry = if ($id -eq 'release-gate') { './scripts/Test-Release.ps1' } else { './tests/Test-Launcher.ps1' }
        if ($body -notmatch "(?m)^        shell: $shell\s*$" -or
            $body -notmatch '(?m)^    runs-on: windows-latest\s*$' -or
            $body -notmatch '(?m)^    timeout-minutes: 15\s*$' -or
            $body -notmatch '(?m)^        uses: actions/checkout@v4\s*$' -or
            $body -notmatch '(?m)^          fetch-depth: 0\s*$' -or
            $body -notmatch "(?m)^        (?:run: |  )$([regex]::Escape($entry))(?:\s|$)") { $id }
    }
)
$gate = [string]$jobs['release-gate']
$releaseGateNeedsBoth = $gate -match '(?m)^    needs:\s*\[powershell-51,\s*powershell-7\]\s*$'
$gateVerifiesTags = $gate -match '\$env:GITHUB_REF_TYPE\s+-eq\s+''tag''' -and
    $gate -match 'VerifyTag\s*=\s*\$true;\s*TagName\s*=\s*\$env:GITHUB_REF_NAME' -and
    $gate -match '(?m)^          \./scripts/Test-Release\.ps1[^\r\n]*-RequireCleanTree -RunBothPowerShell @tagOptions\s*$'
$concurrencyConfigured = $text -match '(?m)^concurrency:\s*$' -and
    $text -match '(?m)^\s+group:\s*\$\{\{ github\.workflow \}\}-\$\{\{ github\.ref \}\}\s*$' -and
    $text -match '(?m)^\s+cancel-in-progress:\s*true\s*$'
$timeoutCount = @([regex]::Matches($text, '(?m)^\s+timeout-minutes:\s*15\s*$')).Count
$timeoutPolicyConfigured = $timeoutCount -eq 3 -and @($requiredJobs | Where-Object {
    $jobs[$_] -notmatch '(?m)^    timeout-minutes: 15\s*$'
}).Count -eq 0
$writePermission = $text -match '(?mi)^[ \t]*(?:permissions:[^\r\n]*\bwrite(?:-all)?\b|[\w-]+:\s*write\b)'
$readOnlyPermissions = -not $writePermission -and $text -match '(?m)^permissions:\r?\n  contents: read\s*$'
$dynamicShell = $text -match 'shell:\s*\$\{\{'
$unsafeTrigger = $text -match '(?mi)^[ \t]*(?:on:\s*.*)?["'']?\bpull_request_target\b'
$result = [pscustomobject]@{
    path = $WorkflowPath
    valid = [bool]($missing.Count -eq 0 -and -not $dynamicShell)
    missing = $missing
    requiredJobs = $requiredJobs
    missingJobs = $missingJobs
    invalidJobs = $invalidJobs
    gateVerifiesTags = $gateVerifiesTags
    releaseGateNeedsBoth = $releaseGateNeedsBoth
    concurrencyConfigured = $concurrencyConfigured
    timeoutPolicyConfigured = $timeoutPolicyConfigured
    timeoutCount = $timeoutCount
    readOnlyPermissions = $readOnlyPermissions
    dynamicShellExpression = $dynamicShell
    unsafeTrigger = $unsafeTrigger
}
if ($unsafeTrigger) { $result.valid = $false }
if ($missingJobs.Count -gt 0 -or $invalidJobs.Count -gt 0 -or -not $gateVerifiesTags -or -not $releaseGateNeedsBoth -or -not $concurrencyConfigured -or -not $timeoutPolicyConfigured -or -not $readOnlyPermissions) { $result.valid = $false }
if (-not $result.valid) { throw ($result | ConvertTo-Json -Depth 4 -Compress) }
$result | ConvertTo-Json -Depth 4
