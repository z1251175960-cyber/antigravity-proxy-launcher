[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$Path,
    [AllowEmptyString()] [string]$ExpectedSha256,
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
. (Join-Path $PSScriptRoot 'LauncherPackage.Common.ps1')
. (Join-Path $PSScriptRoot 'ReleaseManifest.Common.ps1')
if ($PSBoundParameters.ContainsKey('ExpectedSha256') -and $ExpectedSha256 -cnotmatch '\A[0-9a-fA-F]{64}\z') {
    throw 'ExpectedSha256 must contain exactly 64 hex digits.'
}
try { $item = Get-Item -LiteralPath $Path -Force -ErrorAction Stop }
catch { throw 'Cannot locate the package file.' }
if ($item -isnot [IO.FileInfo] -or $item.Extension -ine '.zip' -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    throw 'Expected a regular .zip file.'
}
Add-Type -AssemblyName System.IO.Compression
try { $file = $item.OpenRead() } catch { throw 'Cannot open the package file.' }
try {
    # Keep one read handle for the digest and content checks.
    if ($file.Length -le 0 -or $file.Length -gt 10MB) { throw 'Package file outside size limits.' }
    $hash = (Get-FileHash -InputStream $file -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($ExpectedSha256 -and $hash -ine $ExpectedSha256) { throw 'ZIP SHA-256 mismatch.' }
    $file.Position = 0
    try {
        $archive = [IO.Compression.ZipArchive]::new($file, [IO.Compression.ZipArchiveMode]::Read, $true)
    } catch { throw 'Invalid ZIP container.' }
    try {
        try { $entries = $archive.Entries } catch { throw 'Cannot read ZIP inventory.' }
        $index = Get-LauncherArchiveIndex $entries
        $files = @(Compare-LauncherMembers $root $index)
    } finally { $archive.Dispose() }
    $result = [pscustomobject]@{
        verified = $true
        version = Get-LauncherVersion -Root $root
        pinned = [bool]$ExpectedSha256
        bytes = $file.Length
        sha256 = $hash
        portableContentSha256 = Get-PortableContentDigest $files
        fileCount = $files.Count
        files = $files
    }
} finally { $file.Dispose() }
if ($AsJson) { $result | ConvertTo-Json -Depth 4 -Compress } else { $result }
