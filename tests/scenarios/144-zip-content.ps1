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

Scenario 'Honor the current stream position for binary member data' {
    With-Member @(99,128,255,0) {
        param($s)
        $s.Position = 1
        Equal ([BitConverter]::ToString((Read-LauncherMember $s 3))) '80-FF-00'
        Equal $s.Position 4
    }
}

Scenario 'Refuse unsupported lengths without consuming a single byte' {
    With-Member @(1,2) {
        param($s)
        foreach ($n in -1,0,2097153,4294967296) { Reject { Read-LauncherMember $s $n } 'Invalid member size' }
        Equal $s.Position 0
    }
}

Scenario 'Treat a short final read as data loss rather than zero padding' {
    With-Member @(1,2,3) { param($s) Reject { Read-LauncherMember $s 4 } 'Truncated member' }
}

Scenario 'Stop reading immediately after the first surplus byte' {
    With-Member @(0,0,1,1,2,2) {
        param($s)
        Reject { Read-LauncherMember $s 2 } 'exceeded its declared length'
        Equal $s.Position 3
    }
}

Scenario 'Check the member digest against a fixed independent byte vector' {
    With-Member @(97,98,99) {
        param($s)
        Equal (Get-LauncherMemberHash $s 3) 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad'
    }
}

Scenario 'Read one full-size member without PowerShell byte enumeration' {
    With-Member ([byte[]]::new(2MB)) {
        param($s)
        $b = Read-LauncherMember $s 2MB
        Check ($b -is [byte[]])
        Equal $b.Length 2097152
    }
}

Scenario 'Match all portable names and compare the mapped readme digest with the guide' {
    With-MemberIndex {
        param($index)
        $report = @(Compare-LauncherMembers $root $index)
        Equal $report.path @((Get-LauncherPackageMap).psbase.Keys)
        Equal $report[1].sha256 (Get-FileHash -LiteralPath (Join-Path $root 'docs\WINDOWS.md')).Hash.ToLowerInvariant()
    }
}

Scenario 'Detect a version mismatch before opening a stream of the wrong length' {
    With-MemberIndex {
        param($index)
        $index['VERSION'] = [pscustomobject]@{Length=0}
        Reject { Compare-LauncherMembers $root $index } 'size mismatch: VERSION'
    }
}

Scenario 'Detect a same-length substitution rather than trusting a length check' {
    With-MemberIndex {
        param($index)
        $fake = [pscustomobject]@{Length=$index['LICENSE'].Length}
        Add-Member -InputObject $fake -MemberType ScriptMethod -Name Open -Value { [IO.MemoryStream]::new([byte[]]::new($this.Length)) }
        $index['LICENSE'] = $fake
        Reject { Compare-LauncherMembers $root $index } 'content mismatch: LICENSE'
    }
}
