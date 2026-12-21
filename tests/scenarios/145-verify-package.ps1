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
