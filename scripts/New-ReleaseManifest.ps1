[CmdletBinding()]
param(
    [string]$Root = '',
    [string]$OutputPath = '',
    [switch]$IncludeGeneratedAtUtc
)

$ErrorActionPreference = 'Stop'
if (-not $Root) { $Root = Split-Path $PSScriptRoot -Parent }
$Root = (Resolve-Path -LiteralPath $Root).Path
function Get-ManifestSortKey {
    param([AllowEmptyString()] [string]$Value)

    # Sort-Object's default culture differs between Windows PowerShell and
    # PowerShell 7. Encode UTF-16 code units as fixed-width decimal fields so
    # manifest order is ordinal and identical across both hosts.
    return (($Value.ToCharArray() | ForEach-Object { '{0:D5}' -f [int][char]$_ }) -join '')
}
$version = (Get-Content -LiteralPath (Join-Path $Root 'VERSION') -Raw).Trim()
$excluded = @('launcher.local.json', 'release-manifest.json')
$outputFullPath = if ($OutputPath) { [IO.Path]::GetFullPath($OutputPath) } else { $null }
$files = @(Get-ChildItem -LiteralPath $Root -Recurse -File | Where-Object {
    $fullPath = [IO.Path]::GetFullPath($_.FullName)
    $_.FullName -notmatch '\\.git\\' -and
    $_.FullName -notmatch '\\output\\' -and
    $_.Name -notlike '*.bak' -and
    $_.Name -notin $excluded -and
    (-not $outputFullPath -or -not [StringComparer]::OrdinalIgnoreCase.Equals($fullPath, $outputFullPath))
}) | ForEach-Object {
    $hash = Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256
    [pscustomobject]@{
        path = $_.FullName.Substring($Root.Length + 1).Replace('\', '/')
        bytes = $_.Length
        sha256 = $hash.Hash
    }
} | Sort-Object -Property @{ Expression = { Get-ManifestSortKey -Value ([string]$_.path) } }
$manifest = [pscustomobject]@{
    schemaVersion = 2
    deterministic = [bool](-not $IncludeGeneratedAtUtc)
    rootName = Split-Path $Root -Leaf
    version = $version
    generatedAtUtc = if ($IncludeGeneratedAtUtc) { [DateTime]::UtcNow.ToString('o') } else { $null }
    fileCount = @($files).Count
    contentSha256 = $null
    files = @($files)
}
$canonical = (($manifest.files | ForEach-Object { '{0}|{1}|{2}' -f $_.path, $_.bytes, $_.sha256 }) -join "`n") + "`n"
$digest = [Security.Cryptography.SHA256]::Create()
try {
    $manifest.contentSha256 = ([BitConverter]::ToString($digest.ComputeHash([Text.Encoding]::UTF8.GetBytes($canonical))).Replace('-', '').ToLowerInvariant())
} finally { $digest.Dispose() }
$json = $manifest | ConvertTo-Json -Depth 5
if ($OutputPath) {
    $parent = Split-Path -Path $OutputPath -Parent
    if ($parent -and -not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    Set-Content -LiteralPath $OutputPath -Value $json -Encoding UTF8
}
$json
