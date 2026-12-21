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
