[CmdletBinding()]
param(
    [string]$ExpectedVersion = '',
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$version = (Get-Content -LiteralPath (Join-Path $root 'VERSION') -Raw).Trim()
if (-not $ExpectedVersion) { $ExpectedVersion = $version }
$changelog = Get-Content -LiteralPath (Join-Path $root 'CHANGELOG.md') -Raw
$releaseDocPath = Join-Path $root ("docs\RELEASE-$ExpectedVersion.md")
$releaseDoc = if (Test-Path -LiteralPath $releaseDocPath -PathType Leaf) { Get-Content -LiteralPath $releaseDocPath -Raw } else { '' }
$testingDoc = Get-Content -LiteralPath (Join-Path $root 'docs\TESTING.md') -Raw
$result = [pscustomobject]@{
    versionMatches = [bool]($version -eq $ExpectedVersion -and $version -match '^\d+\.\d+\.\d+$')
    changelogEntry = [bool]($changelog -match "(?m)^## $([regex]::Escape($ExpectedVersion)) - ")
    releaseDocumentPath = $releaseDocPath
    releaseDocumentExists = [bool]$releaseDoc
    releaseDocumentHeading = [bool]($releaseDoc -match "(?m)^# Release v$([regex]::Escape($ExpectedVersion))\s*$")
    testingGuideMentionsReleaseGate = [bool]($testingDoc -match '(?m)Test-Release\.ps1')
    testingGuideMentionsBothHosts = [bool]($testingDoc -match 'RunBothPowerShell|powershell\.exe.*pwsh\.exe')
    valid = $false
}
$result.valid = [bool]($result.versionMatches -and $result.changelogEntry -and $result.releaseDocumentExists -and $result.releaseDocumentHeading -and $result.testingGuideMentionsReleaseGate -and $result.testingGuideMentionsBothHosts)
if (-not $result.valid) { throw ($result | ConvertTo-Json -Depth 4 -Compress) }
if ($AsJson) { $result | ConvertTo-Json -Depth 4 } else { $result | Format-List }
