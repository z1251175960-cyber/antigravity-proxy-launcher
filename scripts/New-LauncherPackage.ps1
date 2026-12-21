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
        $totalBytes = [long]0
        foreach ($name in $payload) {
            $source = Get-LauncherPayloadFile -Root $root -Name $name
            $totalBytes += $source.Length
            if ($totalBytes -gt 8MB) { throw 'Portable ZIP payload exceeds size limit.' }
            $entry = $zip.CreateEntry($name, [IO.Compression.CompressionLevel]::Optimal)
            $entry.LastWriteTime = [DateTimeOffset]::new(2000, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
            $inputStream = $source.OpenRead()
            try {
                $data = Read-LauncherMember $inputStream $source.Length
                $entryStream = $entry.Open()
                try { $entryStream.Write($data,0,$data.Length) } finally { $entryStream.Dispose() }
            } finally { $inputStream.Dispose() }
        }
    } finally { $zip.Dispose() }
    $directory = [IO.Path]::GetDirectoryName($destination)
    $null = [IO.Directory]::CreateDirectory($directory)
    # Only publish a fully written ZIP. The two-argument Move never replaces
    # an existing file, including one created after the initial path check.
    $temporary = Join-Path $directory ('.launcher-' + [guid]::NewGuid().ToString('N') + '.zip')
    $memory.Position = 0
    $digest = (Get-FileHash -InputStream $memory -Algorithm SHA256).Hash.ToLowerInvariant()
    $file = [IO.File]::Open($temporary, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try {
        try { $memory.WriteTo($file) } finally { $file.Dispose() }
        $checked = & (Join-Path $PSScriptRoot 'Test-LauncherPackage.ps1') -Path $temporary -ExpectedSha256 $digest
        if (-not $checked.verified -or $checked.version -cne $version) { throw 'Built package verification failed.' }
        [IO.File]::Move($temporary, $destination)
        $temporary = $null
    } finally {
        if ($temporary) { [IO.File]::Delete($temporary) }
    }
} finally { $memory.Dispose() }

$result = [pscustomobject]@{
    version = $version
    name = [IO.Path]::GetFileName($destination)
    fileCount = $payload.Count
    verified = $checked.verified
    bytes = $checked.bytes
    sha256 = $checked.sha256
    portableContentSha256 = $checked.portableContentSha256
}
if ($AsJson) { $result | ConvertTo-Json -Depth 3 } else { $result }
