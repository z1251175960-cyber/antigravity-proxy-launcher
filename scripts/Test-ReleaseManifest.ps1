[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$ManifestPath,
    [string]$Root = (Split-Path $PSScriptRoot -Parent),
    [switch]$IncludePaths,
    [switch]$RequireMatch,
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
. (Join-Path $PSScriptRoot 'ReleaseManifest.Common.ps1')

# Treat the reference as data only. No path inside it is ever resolved or
# used to open a file. Always enumerate the supplied directory independently.
try {
    $text = Read-BoundedTextFile $ManifestPath -MaxBytes 16777216
    if ($text -notmatch '\A\s*\{') { throw 'expected object' }
    $ref = ConvertFrom-Json -InputObject $text -ErrorAction Stop
    if (($ref.schemaVersion -isnot [int] -and $ref.schemaVersion -isnot [long]) -or
        $ref.schemaVersion -ne 2 -or $ref.files -isnot [array] -or
        ($ref.fileCount -isnot [int] -and $ref.fileCount -isnot [long]) -or
        $ref.fileCount -ne $ref.files.Count -or $ref.fileCount -lt 1 -or
        $ref.version -isnot [string] -or $ref.version -cnotmatch '\A[0-9]+\.[0-9]+\.[0-9]+\z' -or
        $ref.contentSha256 -isnot [string] -or $ref.contentSha256 -cnotmatch '\A[a-f0-9]{64}\z') {
        throw 'invalid metadata'
    }
    $idx = Get-ManifestIndex $ref.files
    if (-not $idx.ContainsKey('VERSION')) { throw 'missing version entry' }
    if ((Get-ManifestContentDigest $ref.files) -cne $ref.contentSha256) { throw 'invalid content digest' }
} catch { throw 'Cannot read a valid schema-2 release manifest.' }

$now = & (Join-Path $PSScriptRoot 'New-ReleaseManifest.ps1') -Root $Root | ConvertFrom-Json
$diff = Compare-ManifestInventory -Reference $ref.files -Current $now.files -IncludePaths:$IncludePaths
$match = ($ref.version -ceq $now.version -and $diff.same -and $ref.contentSha256 -ceq $now.contentSha256)
if ($RequireMatch -and -not $match) { throw 'Source tree does not match the release manifest.' }
$report = [pscustomobject]@{
    valid = $match
    version = $now.version
    referenceVersion = $ref.version
    fileCount = $now.fileCount
    referenceFileCount = $ref.fileCount
    contentSha256 = $now.contentSha256
    referenceContentSha256 = $ref.contentSha256
    differences = $diff
}
if ($AsJson) { $report | ConvertTo-Json -Depth 5 -Compress } else { $report }
