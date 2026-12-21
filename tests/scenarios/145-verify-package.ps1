# Verify a Windows ZIP against a trusted source copy

$verify = Join-Path $root 'scripts\Test-LauncherPackage.ps1'
$build = Join-Path $root 'scripts\New-LauncherPackage.ps1'
$p = Join-Path $temp 'private-fixture [literal].zip'
$info = & $build -OutputPath $p

Scenario 'Verify a complete package without requiring a caller-provided digest' {
    $r = & $verify -Path $p
    Equal $r.verified $true
    Equal $r.pinned $false
    Equal $r.version $info.version
    Equal $r.bytes $info.bytes
    Equal $r.sha256 $info.sha256
    Equal $r.files.Count 12
}

Scenario 'Accept an uppercase digest and produce one JSON document with per-member hashes' {
    $lines = @(& $verify $p -ExpectedSha256 $info.sha256.ToUpperInvariant() -AsJson)
    Equal $lines.Count 1
    Check ($lines[0] -notmatch 'private-fixture')
    $report = $lines[0] | ConvertFrom-Json
    Equal $report.pinned $true
    Equal $report.fileCount 12
    foreach ($row in $report.files) { Check ($row.sha256 -cmatch '^[a-f0-9]{64}$' -and $row.bytes -gt 0) }
}

Scenario 'Reject a mismatched pin before trying to interpret the container' {
    $bad = Join-Path $temp 'untrusted.zip'
    [IO.File]::WriteAllText($bad, 'not a zip')
    Reject { & $verify $bad -ExpectedSha256 ('0'*64) } 'SHA-256 mismatch'
}

Scenario 'Do not treat blank or malformed explicit digest values as an unpinned check' {
    foreach ($pin in @('', ('0'*63), ('f'*65), ('z'*64), ($info.sha256+"`n"))) {
        Reject { & $verify $p -ExpectedSha256 $pin } '64 hex digits'
    }
}

Scenario 'Reject absent files without disclosing parent paths or private names' {
    Reject { & $verify (Join-Path $temp 'private-fixture-missing.zip') } 'Cannot locate'
}

Scenario 'Require a ZIP file rather than a directory or a renamed file' {
    $folder = Join-Path $temp 'fake.zip'
    $null = [IO.Directory]::CreateDirectory($folder)
    Reject { & $verify $folder } 'regular .zip'
    $other = Join-Path $temp 'archive.bin'
    [IO.File]::Copy($p, $other)
    Reject { & $verify $other } 'regular .zip'
}

Scenario 'Reject zero-length and oversized package files prior to decoding' {
    $f = Join-Path $temp 'limits.zip'
    foreach ($n in 0,10485761) {
        $s = [IO.File]::Create($f)
        try { $s.SetLength($n) } finally { $s.Dispose() }
        Reject { & $verify $f } 'outside size limits'
    }
}

Scenario 'Release the input handle after rejecting a corrupt directory' {
    $f = Join-Path $temp 'corrupt.zip'
    [IO.File]::WriteAllText($f, 'private-fixture')
    Reject { & $verify $f } 'Invalid ZIP container'
    $s = [IO.File]::Open($f, 'Open', 'ReadWrite', 'None')
    try { Check $s.CanWrite } finally { $s.Dispose() }
}

Scenario 'Reject a genuine ZIP containing an unexpected file even with a matching container pin' {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $extra = Join-Path $temp 'extra.zip'
    [IO.File]::Copy($p,$extra)
    $zip = [IO.Compression.ZipFile]::Open($extra, 'Update')
    try { $null = $zip.CreateEntry('private-fixture') } finally { $zip.Dispose() }
    Reject { & $verify $extra -ExpectedSha256 (Get-FileHash -LiteralPath $extra).Hash } 'Unexpected portable'
    Check (-not [IO.File]::Exists((Join-Path $temp 'private-fixture')))
}

Scenario 'Reject a modified VERSION inside a real package and leave the original untouched' {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $bad = Join-Path $temp 'different-version.zip'
    [IO.File]::Copy($p,$bad)
    $zip = [IO.Compression.ZipFile]::Open($bad, 'Update')
    try {
        $s = $zip.GetEntry('VERSION').Open()
        try { $s.WriteByte(0) } finally { $s.Dispose() }
    } finally { $zip.Dispose() }
    Reject { & $verify $bad } 'content mismatch: VERSION'
    Equal (Get-FileHash -LiteralPath $p).Hash.ToLowerInvariant() $info.sha256
}
