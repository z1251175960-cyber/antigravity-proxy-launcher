[CmdletBinding()]
param(
    [string]$Root = '',
    [string]$OutputPath = ''
)

$ErrorActionPreference = 'Stop'
if (-not $Root) { $Root = Split-Path $PSScriptRoot -Parent }
$Root = (Resolve-Path -LiteralPath $Root).Path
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
}
$manifest = [pscustomobject]@{
    schemaVersion = 1
    version = $version
    generatedAtUtc = [DateTime]::UtcNow.ToString('o')
    files = @($files | Sort-Object path)
}
$json = $manifest | ConvertTo-Json -Depth 5
if ($OutputPath) {
    $parent = Split-Path -Path $OutputPath -Parent
    if ($parent -and -not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    Set-Content -LiteralPath $OutputPath -Value $json -Encoding UTF8
}
$json
