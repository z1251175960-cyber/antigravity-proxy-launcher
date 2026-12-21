# Check bounded decompression against the source payload

. (Join-Path $root 'scripts\LauncherPackage.Common.ps1')
function With-Member([byte[]]$Bytes, [scriptblock]$Inspect) {
    $source = [IO.MemoryStream]::new($Bytes, $false)
    try { & $Inspect $source } finally { $source.Dispose() }
}
function With-MemberIndex([scriptblock]$Inspect) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $path = Join-Path $temp ([guid]::NewGuid().ToString('N') + '.zip')
    $null = & (Join-Path $root 'scripts\New-LauncherPackage.ps1') -OutputPath $path
    $archive = [IO.Compression.ZipFile]::OpenRead($path)
    try { & $Inspect (Get-LauncherArchiveIndex $archive.Entries) } finally { $archive.Dispose() }
}

Scenario 'Preserve a one-byte array and leave its stream open for the caller' {
    With-Member @(0) {
        param($s)
        $b = Read-LauncherMember $s 1
        Check ($b -is [byte[]])
        Equal ([int]$b[0]) 0
        Check $s.CanRead
    }
}
