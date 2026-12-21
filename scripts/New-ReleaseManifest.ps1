[CmdletBinding()]
param(
    [string]$Root = '',
    [string]$OutputPath = '',
    [switch]$IncludeGeneratedAtUtc
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ProxyLauncher.Common.ps1')
if (-not $Root) { $Root = Split-Path $PSScriptRoot -Parent }
try { $source = Get-Item -LiteralPath $Root -Force -ErrorAction Stop }
catch { throw 'Cannot open manifest root.' }
if ($source -isnot [IO.DirectoryInfo] -or ($source.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    throw 'Expected a regular manifest root directory.'
}
$Root = $source.FullName
$prefix = $Root.TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
$version = Get-LauncherVersion -Root $Root
$outputFullPath = $null
if ($OutputPath) {
    $provider = $drive = $null
    $outputFullPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath(
        $OutputPath,[ref]$provider,[ref]$drive)
    if ($provider.Name -ne 'FileSystem' -or [IO.Path]::GetExtension($outputFullPath) -ine '.json') {
        throw 'Manifest output must be a JSON file on disk.'
    }
    if ([IO.Path]::GetFileName($outputFullPath) -in 'launcher.local.json','launcher.example.json' -or
        $outputFullPath -match '(^|[\\/])\.git([\\/]|$)') {
        throw 'Reserved manifest output location.'
    }
}
# Prune relative directory entries before descending. The checkout itself can
# live under a parent called "output"; never follow a junction outside it.
$pending = [Collections.Generic.Stack[string]]::new()
$pending.Push($Root)
$files = [Collections.Generic.SortedDictionary[string,object]]::new([StringComparer]::Ordinal)
while ($pending.Count) {
    foreach ($entry in Get-ChildItem -LiteralPath $pending.Pop() -Force -ErrorAction Stop) {
        if ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        if ($entry.Name -eq '.git') { continue }
        if ($entry.PSIsContainer) {
            if ($entry.Name -ne 'output') { $pending.Push($entry.FullName) }
            continue
        }
        if ($entry.Name -in @('launcher.local.json', 'release-manifest.json') -or
            $entry.Name -match '^\.env(?:\.|$)|\.lnk$|\.bak(?:\.\d+)?$|\.test\.vbs$' -or
            [StringComparer]::OrdinalIgnoreCase.Equals($entry.FullName, $outputFullPath)) { continue }
        $path = $entry.FullName.Substring($prefix.Length).Replace('\', '/')
        # Bytes and hash must describe the same locked read, not a directory
        # listing sampled before the file was opened.
        try {
            $stream = $entry.OpenRead()
            try {
                $size = $stream.Length
                $hash = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash
                if ($stream.Position -ne $size) { throw 'short manifest read' }
            } finally { $stream.Dispose() }
        } catch { throw 'Cannot read a complete manifest entry.' }
        $files.Add($path, [pscustomobject]@{ path=$path; bytes=$size; sha256=$hash })
    }
}
$manifest = [pscustomobject]@{
    schemaVersion = 2
    deterministic = [bool](-not $IncludeGeneratedAtUtc)
    rootName = $source.Name
    version = $version
    generatedAtUtc = if ($IncludeGeneratedAtUtc) { [DateTime]::UtcNow.ToString('o') } else { $null }
    fileCount = $files.Count
    contentSha256 = $null
    files = @($files.Values)
}
$canonical = (($manifest.files | ForEach-Object { '{0}|{1}|{2}' -f $_.path, $_.bytes, $_.sha256 }) -join "`n") + "`n"
$digest = [Security.Cryptography.SHA256]::Create()
try {
    $manifest.contentSha256 = ([BitConverter]::ToString($digest.ComputeHash([Text.Encoding]::UTF8.GetBytes($canonical))).Replace('-', '').ToLowerInvariant())
} finally { $digest.Dispose() }
# PS 5.1 always escapes HTML characters. Match it explicitly on PowerShell 7,
# and write compact UTF-8 without a BOM with exactly one LF on either host.
$jsonOptions = @{}
if ((Get-Command ConvertTo-Json).Parameters.ContainsKey('EscapeHandling')) {
    $jsonOptions.EscapeHandling = 'EscapeHtml'
}
$json = $manifest | ConvertTo-Json -Depth 5 -Compress @jsonOptions
if ($outputFullPath) {
    $bytes = [Text.UTF8Encoding]::new($false).GetBytes($json + "`n")
    if (Test-Path -LiteralPath $outputFullPath) {
        # Deterministic builds can be repeated; never replace unrelated data.
        $prior = Get-Item -LiteralPath $outputFullPath -Force
        if ($prior -isnot [IO.FileInfo] -or ($prior.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
            $prior.Length -ne $bytes.Length) { throw 'Refusing to overwrite manifest destination.' }
        $hash = [Security.Cryptography.SHA256]::Create()
        try { $expected = [BitConverter]::ToString($hash.ComputeHash($bytes)).Replace('-', '') }
        finally { $hash.Dispose() }
        if ((Get-FileHash -LiteralPath $outputFullPath).Hash -cne $expected) {
            throw 'Refusing to overwrite manifest destination.'
        }
    } else {
        $folder = [IO.Path]::GetDirectoryName($outputFullPath)
        $null = [IO.Directory]::CreateDirectory($folder)
        $stage = Join-Path $folder ('.manifest-' + [guid]::NewGuid().ToString('N') + '.tmp')
        $file = [IO.File]::Open($stage, 'CreateNew', 'Write', 'None')
        try {
            try { $file.Write($bytes,0,$bytes.Length) } finally { $file.Dispose() }
            [IO.File]::Move($stage,$outputFullPath)
            $stage = $null
        } finally { if ($stage) { [IO.File]::Delete($stage) } }
    }
}

$json
