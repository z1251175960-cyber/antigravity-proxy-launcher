[CmdletBinding()]
param(
    [string]$ExpectedVersion = '',
    [string]$ManifestPath = ''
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
if ($git) {
    & $git.Source -C $root diff --check
    if ($LASTEXITCODE -ne 0) { throw 'git diff --check failed.' }
}

$hostExe = if ($PSVersionTable.PSEdition -eq 'Core') {
    Join-Path $PSHOME 'pwsh.exe'
} else {
    Join-Path $PSHOME 'powershell.exe'
}
$testScript = Join-Path $root 'tests\Test-Launcher.ps1'
& $hostExe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $testScript
if ($LASTEXITCODE -ne 0) { throw "Launcher tests failed with exit code $LASTEXITCODE." }

$manifestScript = Join-Path $root 'scripts\New-ReleaseManifest.ps1'
$manifestJson = & $hostExe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $manifestScript
if ($LASTEXITCODE -ne 0) { throw "Manifest generation failed with exit code $LASTEXITCODE." }
$manifest = $manifestJson | ConvertFrom-Json
if ($manifest.version -ne $actualVersion) { throw 'Generated manifest version does not match VERSION.' }
if (@($manifest.files).Count -lt 5) { throw 'Generated manifest contains too few files.' }
foreach ($file in @($manifest.files)) {
    if ($file.path -match '^[A-Za-z]:|^/') { throw "Manifest path is not repository-relative: $($file.path)" }
}
if ($ManifestPath) {
    $parent = Split-Path -Path $ManifestPath -Parent
    if ($parent -and -not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    Set-Content -LiteralPath $ManifestPath -Value ($manifest | ConvertTo-Json -Depth 5) -Encoding UTF8
}

[pscustomobject]@{
    version = $actualVersion
    tests = 'passed'
    manifestFiles = @($manifest.files).Count
    manifestPath = if ($ManifestPath) { $ManifestPath } else { $null }
} | ConvertTo-Json -Depth 3
