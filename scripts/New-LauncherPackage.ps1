[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$OutputPath,
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
$version = Get-LauncherVersion -Root $root
$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
if ([IO.Path]::GetExtension($destination) -ine '.zip') { throw 'OutputPath must be a new .zip file.' }
if (Test-Path -LiteralPath $destination) { throw 'Refusing to overwrite an existing package.' }

. (Join-Path $PSScriptRoot 'LauncherPackage.Common.ps1')
$payload = @((Get-LauncherPackageMap).psbase.Keys)
Add-Type -AssemblyName System.IO.Compression
$memory = [IO.MemoryStream]::new()
try {
    $zip = [IO.Compression.ZipArchive]::new($memory, [IO.Compression.ZipArchiveMode]::Create, $true)
    try {
        foreach ($name in $payload) {
            $source = Get-LauncherPayloadFile -Root $root -Name $name
            $entry = $zip.CreateEntry($name, [IO.Compression.CompressionLevel]::Optimal)
            $entry.LastWriteTime = [DateTimeOffset]::new(2000, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
            $inputStream = $source.OpenRead()
            try {
                $entryStream = $entry.Open()
                try { $inputStream.CopyTo($entryStream) } finally { $entryStream.Dispose() }
            } finally { $inputStream.Dispose() }
        }
    } finally { $zip.Dispose() }
    $null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($destination))
    $file = [IO.File]::Open($destination, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try { $memory.WriteTo($file) } finally { $file.Dispose() }
} finally { $memory.Dispose() }

$result = [pscustomobject]@{
    version = $version
    name = [IO.Path]::GetFileName($destination)
    fileCount = $payload.Count
    bytes = (Get-Item -LiteralPath $destination).Length
    sha256 = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash.ToLowerInvariant()
}
if ($AsJson) { $result | ConvertTo-Json -Depth 3 } else { $result }
