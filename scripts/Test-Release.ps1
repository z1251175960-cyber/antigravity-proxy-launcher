[CmdletBinding()]
param(
    [string]$ExpectedVersion = '',
    [string]$ManifestPath = '',
    [switch]$RequireCleanTree,
    [switch]$VerifyTag,
    [string]$TagName = '',
    [switch]$RunBothPowerShell,
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$versionPath = Join-Path $root 'VERSION'
$actualVersion = (Get-Content -LiteralPath $versionPath -Raw).Trim()
if ($ExpectedVersion -and $ExpectedVersion -ne $actualVersion) {
    throw "VERSION contains '$actualVersion', expected '$ExpectedVersion'."
}
if ($actualVersion -notmatch '^\d+\.\d+\.\d+$') {
    throw "VERSION is not a semantic three-part version: $actualVersion"
}

$git = Get-Command git.exe -ErrorAction SilentlyContinue
if (-not $git -and ($RequireCleanTree -or $VerifyTag)) {
    throw 'git.exe is required to check the working tree or verify a release tag.'
}
function Assert-ReleaseTree {
    $dirty = @(& $git.Source -C $root status --porcelain)
    if ($LASTEXITCODE -ne 0) { throw 'git status failed.' }
    if ($dirty.Count -gt 0) { throw "Working tree is not clean: $($dirty -join '; ')" }
}
if ($git) {
    & $git.Source -C $root diff --check
    if ($LASTEXITCODE -ne 0) { throw 'git diff --check failed.' }
    & $git.Source -C $root diff --cached --check
    if ($LASTEXITCODE -ne 0) { throw 'git diff --cached --check failed.' }
    if ($RequireCleanTree) { Assert-ReleaseTree }
}
if ($VerifyTag) {
    if (-not $TagName) { $TagName = "v$actualVersion" }
    # Enforce name, tag type, subject, version and peeled commit together.
    $metadata = & (Join-Path $root 'scripts\Test-ReleaseMetadata.ps1') -ExpectedVersion $actualVersion -TagName $TagName -RequireTag -AsJson | ConvertFrom-Json
    if (-not $metadata.tagMatchesHead) { throw 'Release tag does not resolve to HEAD.' }
}
$workflow = & (Join-Path $root 'scripts\Test-Workflow.ps1') | ConvertFrom-Json
if (-not $workflow.valid) { throw 'Workflow policy check failed.' }

$hostExe = if ($PSVersionTable.PSEdition -eq 'Core') {
    Join-Path $PSHOME 'pwsh.exe'
} else {
    Join-Path $PSHOME 'powershell.exe'
}
$testScript = Join-Path $root 'tests\Test-Launcher.ps1'
$testHosts = @($hostExe)
if ($RunBothPowerShell) {
    $testHosts = @(
        (Get-Command powershell.exe -ErrorAction SilentlyContinue).Source,
        (Get-Command pwsh.exe -ErrorAction SilentlyContinue).Source
    ) | Where-Object { $_ } | Select-Object -Unique
    if ($testHosts.Count -lt 2) { throw 'RunBothPowerShell requires both powershell.exe and pwsh.exe.' }
}
. (Join-Path $PSScriptRoot 'ScenarioEvidence.Common.ps1')
$scenarioIndex = & (Join-Path $PSScriptRoot 'Test-ScenarioIndex.ps1') -Root $root
if (-not $scenarioIndex.valid -or $scenarioIndex.version -cne $actualVersion) { throw 'Invalid scenario index.' }
$scenarioEvidence = @()
$testedHosts = @()
$maintenanceTestScript = Join-Path $root 'tests\Test-Maintenance.ps1'
foreach ($testHost in $testHosts) {
    foreach ($scriptPath in $testScript, $maintenanceTestScript) {
        $testOptions = @()
        if ($scriptPath -eq $testScript) { $testOptions += '-ReportScenarios' }
        $output = @(& $testHost -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $scriptPath @testOptions)
        $code = $LASTEXITCODE
        if (-not $AsJson -or $code -ne 0) { $output | ForEach-Object { Write-Host $_ } }
        if ($code -ne 0) { throw "Tests '$scriptPath' failed in '$testHost' with exit code $code." }
        if ($scriptPath -eq $testScript) {
            $major = if ([IO.Path]::GetFileName($testHost) -ieq 'powershell.exe') { 5 } else { 7 }
            $scenarioEvidence += Read-ScenarioEvidence -Lines $output -Index $scenarioIndex -HostMajor $major
        }
    }
    $testedHosts += $testHost
}

$jsonContract = $null
if ($RunBothPowerShell) {
    $contractScript = Join-Path $root 'scripts\Test-JsonContract.ps1'
    $contractJson = & $hostExe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $contractScript -AsJson
    if ($LASTEXITCODE -ne 0) { throw "Cross-version JSON contract failed with exit code $LASTEXITCODE." }
    $jsonContract = $contractJson | ConvertFrom-Json
    if (-not $jsonContract.valid) { throw 'Cross-version JSON contract returned invalid.' }
}
$documentationScript = Join-Path $root 'scripts\Test-Documentation.ps1'
$documentationJson = & $hostExe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $documentationScript -ExpectedVersion $actualVersion -AsJson
if ($LASTEXITCODE -ne 0) { throw "Documentation consistency check failed with exit code $LASTEXITCODE." }
$documentation = $documentationJson | ConvertFrom-Json
if (-not $documentation.valid) { throw 'Documentation consistency check returned invalid.' }

. (Join-Path $PSScriptRoot 'LauncherPackage.Common.ps1')
. (Join-Path $PSScriptRoot 'ReleaseManifest.Common.ps1')
$manifestScript = Join-Path $root 'scripts\New-ReleaseManifest.ps1'
# Invoke in-process to avoid a lossy native console code-page round trip.
# The generator owns both output exclusion and the exact bytes on disk.
$manifestJson = & $manifestScript -OutputPath $ManifestPath
$manifest = $manifestJson | ConvertFrom-Json
if ($manifest.version -ne $actualVersion) { throw 'Generated manifest version does not match VERSION.' }
if (@($manifest.files).Count -lt 5) { throw 'Generated manifest contains too few files.' }
foreach ($file in @($manifest.files)) {
    if ($file.path -match '^[A-Za-z]:|^/') { throw "Manifest path is not repository-relative: $($file.path)" }
}
$manifestSha256 = $null
if ($ManifestPath) {
    $manifestSha256 = (Get-FileHash -LiteralPath $ManifestPath -Algorithm SHA256).Hash.ToLowerInvariant()
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        $expected = $sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($manifestJson + "`n"))
        if ($manifestSha256 -ne [BitConverter]::ToString($expected).Replace('-', '')) {
            throw 'Release manifest bytes do not match canonical UTF-8 JSON.'
        }
    } finally { $sha.Dispose() }
}

if ($RequireCleanTree) { Assert-ReleaseTree }

[pscustomobject]@{
    version = $actualVersion
    tests = 'passed'
    testHosts = @($testedHosts)
    scenarioIndex = $scenarioIndex
    scenarioEvidence = $scenarioEvidence
    manifestFiles = @($manifest.files).Count
    manifestSha256 = $manifestSha256
    contentSha256 = $manifest.contentSha256
    portableContentSha256 = Get-PortableContentDigest $manifest.files -FromSource
    manifestPath = if ($ManifestPath) { $ManifestPath } else { $null }
    jsonContract = if ($jsonContract) { 'passed' } else { $null }
    documentation = 'passed'
    workflow = 'passed'
    verifiedTag = if ($VerifyTag) { $metadata.tagName } else { $null }
    verifiedTagObject = if ($VerifyTag) { $metadata.tagObject } else { $null }
    verifiedCommit = if ($VerifyTag) { $metadata.tagCommit } else { $null }
    cleanTreeRequired = [bool]$RequireCleanTree
    tagVerified = [bool]$VerifyTag
} | ConvertTo-Json -Depth 3
