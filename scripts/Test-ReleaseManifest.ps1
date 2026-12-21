[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$ManifestPath,
    [ValidateNotNullOrEmpty()] [string]$Root,
    [switch]$IncludePaths,
    [switch]$RequireMatch,
    [switch]$AsJson,
    [AllowEmptyString()] [string]$ExpectedSha256
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
# Resolve after parameter binding so powershell.exe -File has a script root.
if (-not $PSBoundParameters.ContainsKey('Root')) { $Root = Split-Path $PSScriptRoot -Parent }
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
. (Join-Path $PSScriptRoot 'ReleaseManifest.Common.ps1')

# Treat the reference as data only. No path inside it is ever resolved or
# used to open a file. Always enumerate the supplied directory independently.
$pin = @{}
if ($PSBoundParameters.ContainsKey('ExpectedSha256')) {
    if ($ExpectedSha256 -cnotmatch '\A[A-Fa-f0-9]{64}\z') { throw 'ExpectedSha256 must contain exactly 64 hex digits.' }
    $pin.ExpectedSha256 = $ExpectedSha256
}
try {
    $text = Read-BoundedTextFile $ManifestPath -MaxBytes 16777216 @pin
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
} catch {
    if ($_.Exception.Message -ceq 'Input SHA-256 mismatch.') { throw 'Manifest SHA-256 mismatch.' }
    throw 'Cannot read a valid schema-2 release manifest.'
}

$now = & (Join-Path $PSScriptRoot 'New-ReleaseManifest.ps1') -Root $Root | ConvertFrom-Json
$diff = Compare-ManifestInventory -Reference $ref.files -Current $now.files -IncludePaths:$IncludePaths
$match = ($ref.version -ceq $now.version -and $diff.same -and $ref.contentSha256 -ceq $now.contentSha256)
if ($RequireMatch -and -not $match) { throw 'Source tree does not match the release manifest.' }
$report = [pscustomobject]@{
    valid = $match
    pinned = [bool]$ExpectedSha256
    version = $now.version
    referenceVersion = $ref.version
    fileCount = $now.fileCount
    referenceFileCount = $ref.fileCount
    contentSha256 = $now.contentSha256
    referenceContentSha256 = $ref.contentSha256
    differences = $diff
}
if ($AsJson) { $report | ConvertTo-Json -Depth 5 -Compress } else { $report }
