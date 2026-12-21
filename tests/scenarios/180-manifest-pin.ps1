# Verify an optional trusted file digest before decoding a release manifest

$dir = Join-Path $temp 'source'
$null = [IO.Directory]::CreateDirectory($dir)
[IO.File]::WriteAllText((Join-Path $dir 'VERSION'),'1.0.0')
$path = Join-Path $temp 'release-manifest.json'
$check = Join-Path $root 'scripts\Test-ReleaseManifest.ps1'
$text = & (Join-Path $root 'scripts\New-ReleaseManifest.ps1') -Root $dir -OutputPath $path
$hash = (Get-FileHash -LiteralPath $path).Hash

Scenario 'Verify the exact manifest digest and the actual source in one invocation' {
    $r = & $check -Root $dir -ManifestPath $path -ExpectedSha256 $hash -RequireMatch -AsJson | ConvertFrom-Json
    Equal $r.valid $true
    Equal $r.pinned $true
    Equal $r.contentSha256 ($text | ConvertFrom-Json).contentSha256
}

Scenario 'Distinguish an unpinned comparison from a trusted file digest check' {
    $r = & $check -Root $dir -ManifestPath $path -RequireMatch
    Equal $r.valid $true
    Equal $r.pinned $false
}

Scenario 'Accept the lowercase hexadecimal spelling used in a checksum listing' {
    $r = & $check $path -Root $dir -ExpectedSha256 $hash.ToLowerInvariant()
    Equal $r.pinned $true
    Equal $r.fileCount 1
}

Scenario 'Reject an empty explicit pin rather than silently making it optional' {
    foreach ($pin in @('',' ',('0'*65),('z'*64),($hash+"`n"))) {
        Reject { & $check $path -Root $dir -ExpectedSha256 $pin } '64 hex digits'
    }
}

Scenario 'Reject an inventory hash supplied as the whole-file hash' {
    $content = ($text | ConvertFrom-Json).contentSha256
    Reject { & $check $path -Root $dir -ExpectedSha256 $content } 'Manifest SHA-256 mismatch'
}

Scenario 'Stop at the digest mismatch before parsing a modified document' {
    $bad = Join-Path $temp 'private-fixture.json'
    [IO.File]::WriteAllText($bad,'private-fixture')
    Reject { & $check $bad -Root $dir -ExpectedSha256 $hash } 'Manifest SHA-256 mismatch'
}

Scenario 'Include the trailing line ending rather than hashing a reserialized object' {
    $other = Join-Path $temp 'crlf.json'
    [IO.File]::WriteAllText($other,($text+"`r`n"))
    Reject { & $check $other -Root $dir -ExpectedSha256 $hash } 'Manifest SHA-256 mismatch'
    Equal (& $check $other -Root $dir -ExpectedSha256 (Get-FileHash -LiteralPath $other).Hash).valid $true
}

Scenario 'Treat an added UTF-8 byte order mark as a file change' {
    $other = Join-Path $temp 'bom.json'
    [IO.File]::WriteAllText($other,($text+"`n"),[Text.UTF8Encoding]::new($true))
    Reject { & $check $other -Root $dir -ExpectedSha256 $hash } 'Manifest SHA-256 mismatch'
    Equal (& $check $other -Root $dir -ExpectedSha256 (Get-FileHash -LiteralPath $other).Hash).valid $true
}

Scenario 'Keep ordinary bounded text reads strict about a malformed explicit pin' {
    Reject { Read-BoundedTextFile $path -ExpectedSha256 'private-fixture' } '64 hex digits'
    Equal (Read-BoundedTextFile $path -ExpectedSha256 $hash) ($text+"`n")
}

Scenario 'Do not treat a correctly pinned report as proof that the source still matches' {
    $extra = Join-Path $dir 'other.txt'
    [IO.File]::WriteAllText($extra,'changed')
    $r = & $check $path -Root $dir -ExpectedSha256 $hash
    Equal $r.pinned $true
    Equal $r.valid $false
    Equal $r.differences.addedCount 1
    Reject { & $check $path -Root $dir -ExpectedSha256 $hash -RequireMatch } 'does not match'
}
