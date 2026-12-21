[CmdletBinding()]
param(
    [ValidateRange(0, 9999)] [int]$Series = 0,
    [ValidateRange(0, 999)] [int]$CaseNumber = 0,
    [ValidateRange(0, 100000)] [int]$ExpectedCount = 0,
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if ($CaseNumber -and -not $Series) { throw 'Select a series for a single case.' }
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'TestSupport.ps1')
. (Join-Path $PSScriptRoot 'LoopbackFixture.ps1')
. (Join-Path $root 'scripts\ProxyLauncher.Common.ps1')
. (Join-Path $root 'scripts\ProxyDiagnostics.ps1')
$script:passed = [Collections.Generic.List[string]]::new()
$script:assertions = 0

# Isolate each case in its own scope. In particular, any shadowed process,
# registry or network cmdlets are gone before the following case runs.
function Scenario([string]$Name, [scriptblock]$Run) {
    $script:index++
    if ($CaseNumber -and $script:index -ne $CaseNumber) { return }
    $key = '{0}.{1}' -f $script:group, $script:index
    $before = $script:assertions
    try {
        $output = @(& $Run)
        if ($output.Count) { throw "Unexpected pipeline output ($($output.Count) item(s))." }
        if ($before -eq $script:assertions) { throw 'No assertion ran.' }
    } catch {
        throw "Scenario $key [$Name] failed: $($_.Exception.Message) at $($_.InvocationInfo.ScriptLineNumber)"
    }
    $script:passed.Add($key)
}

function Check([bool]$Condition, [string]$Message = 'condition was false') {
    $script:assertions++
    if (-not $Condition) { throw $Message }
}

function Equal($Actual, $Expected) {
    # Do not let PowerShell convert $false, 0, an empty string or $null into
    # each other. Avoid echoing actual values: they may contain private data.
    if ($null -eq $Expected) {
        Check ($null -eq $Actual) 'expected null'
    } elseif ($Expected -is [array]) {
        Check ($Actual -is [array] -and $Actual.Length -eq $Expected.Length) 'array type or length mismatch'
        for ($n = 0; $n -lt $Expected.Length; $n++) { Equal $Actual[$n] $Expected[$n] }
    } elseif ($Expected -is [string]) {
        Check ($Actual -is [string] -and [StringComparer]::Ordinal.Equals($Actual, $Expected)) 'string mismatch'
    } elseif ($Expected -is [bool]) {
        Check ($Actual -is [bool] -and $Actual -eq $Expected) 'boolean mismatch'
    } elseif ($Expected -is [int] -or $Expected -is [long]) {
        Check (($Actual -is [int] -or $Actual -is [long]) -and $Actual -eq $Expected) 'integer mismatch'
    } else {
        Check ($Expected.Equals($Actual)) 'value mismatch'
    }
}

function Reject([scriptblock]$Call, [string]$Pattern) {
    $failure = $null
    try { $null = & $Call } catch { $failure = $_.Exception.Message }
    Check ($null -ne $failure) 'expected a rejection'
    Check ($failure -match $Pattern) "expected error family: $Pattern"
    Check ($failure -notmatch 'private-fixture') 'error disclosed the private fixture'
}

$files = @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'scenarios') -File -Filter '*.ps1' | Sort-Object Name)
$groups = @{}
foreach ($file in $files) {
    if ($file.Name -cnotmatch '^([0-9]+)-[a-z0-9-]+\.ps1$') { throw "Invalid scenario file name: $($file.Name)" }
    $script:group = [int]$Matches[1]
    if ($Series -and $script:group -ne $Series) { continue }
    if ($groups.ContainsKey($script:group)) { throw "Duplicate scenario group: $script:group" }
    $script:index = 0
    $temp = New-LauncherTestDirectory
    try {
        $extra = @(& { . $file.FullName })
        if ($extra.Count) { throw "Unexpected fixture output in group $script:group." }
    } finally { Remove-LauncherTestDirectory $temp }
    if (-not $script:index) { throw "No scenarios in group $script:group." }
    $groups[$script:group] = $script:index
}
if (-not $script:passed.Count) { throw 'No scenarios matched.' }
if ($ExpectedCount -and $script:passed.Count -ne $ExpectedCount) { throw "Expected $ExpectedCount scenarios; ran $($script:passed.Count)." }
$summary = [ordered]@{
    version = Get-LauncherVersion -Root $root
    hostVersion = $PSVersionTable.PSVersion.ToString()
    series = $groups.Count
    passed = $script:passed.Count
    assertions = $script:assertions
    cases = $script:passed.ToArray()
}
if ($AsJson) { $summary | ConvertTo-Json -Depth 4 -Compress }
else { Write-Host "Launcher scenarios: $($summary.passed) passed in $($summary.series) groups, $($summary.assertions) assertions." }
