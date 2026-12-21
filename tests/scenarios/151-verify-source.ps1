# Verify a complete exported source directory against a release manifest

$verify = Join-Path $root 'scripts\Test-ReleaseManifest.ps1'
$generate = Join-Path $root 'scripts\New-ReleaseManifest.ps1'
function With-Report([scriptblock]$RunSample, [switch]$Timestamp) {
    $parent = Join-Path $temp ([guid]::NewGuid().ToString('N'))
    $dir = Join-Path $parent 'source'
    $null = [IO.Directory]::CreateDirectory($dir)
    [IO.File]::WriteAllText((Join-Path $dir 'VERSION'),'1.2.3')
    [IO.File]::WriteAllText((Join-Path $dir 'private-fixture.txt'),'ABC')
    $manifest = Join-Path $parent 'manifest.json'
    $text = & $generate -Root $dir -OutputPath $manifest -IncludeGeneratedAtUtc:$Timestamp
    & $RunSample $dir $manifest $text
}

Scenario 'Verify the full reference without exposing names in machine output' {
    With-Report {
        param($d,$m,$text)
        $raw = & $verify -ManifestPath $m -Root $d -AsJson -RequireMatch
        Check ($raw -notmatch 'private-fixture')
        $r = $raw | ConvertFrom-Json
        Equal $r.valid $true
        Equal $r.contentSha256 ($text | ConvertFrom-Json).contentSha256
        Equal $r.fileCount 2
    }
}

Scenario 'Accept a relocated export and a reference that recorded a generation timestamp' {
    With-Report -Timestamp -RunSample {
        param($d,$m)
        $dest = $d + '-renamed'
        [IO.Directory]::CreateDirectory($dest) | Out-Null
        foreach ($f in 'VERSION','private-fixture.txt') { [IO.File]::Copy((Join-Path $d $f),(Join-Path $dest $f)) }
        Equal (& $verify $m -Root $dest -RequireMatch).valid $true
    }
}

Scenario 'Expose a same-length edit only in explicitly requested detail output' {
    With-Report {
        param($d,$m)
        [IO.File]::WriteAllText((Join-Path $d 'private-fixture.txt'),'ABD')
        $r = & $verify $m -Root $d -IncludePaths
        Equal $r.valid $false
        Equal $r.differences.changed @('private-fixture.txt')
        Reject { & $verify $m -Root $d -RequireMatch } 'does not match'
    }
}

Scenario 'Return both sides of a renamed file without opening reference paths' {
    With-Report {
        param($d,$m)
        [IO.File]::Move((Join-Path $d 'private-fixture.txt'),(Join-Path $d 'other.txt'))
        $r = & $verify $m -Root $d -IncludePaths -AsJson | ConvertFrom-Json
        Equal $r.differences.added @('other.txt')
        Equal $r.differences.removed @('private-fixture.txt')
        Equal $r.differences.changedCount 0
    }
}

Scenario 'Ignore local settings and the reserved in-tree release report' {
    With-Report {
        param($d,$m)
        $local = Join-Path $d 'release-manifest.json'
        [IO.File]::Copy($m,$local)
        [IO.File]::WriteAllText((Join-Path $d 'launcher.local.json'),'{}')
        Equal (& $verify $local -Root $d).valid $true
    }
}

Scenario 'Detect a version metadata mismatch even with a matching inventory digest' {
    With-Report {
        param($d,$m,$text)
        [IO.File]::WriteAllText($m,$text.Replace('1.2.3','1.2.4'))
        $r = & $verify $m -Root $d
        Equal $r.differences.same $true
        Equal $r.referenceVersion '1.2.4'
        Equal $r.valid $false
    }
}

Scenario 'Reject a declared count that disagrees with the inventory' {
    With-Report {
        param($d,$m,$text)
        [IO.File]::WriteAllText($m,$text.Replace('"fileCount":2','"fileCount":3'))
        Reject { & $verify $m -Root $d } 'schema-2'
    }
}

Scenario 'Do not trust a changed file row paired with a stale content digest' {
    With-Report {
        param($d,$m,$text)
        [IO.File]::WriteAllText($m,$text.Replace('"bytes":3','"bytes":1'))
        Reject { & $verify $m -Root $d } 'schema-2'
    }
}

Scenario 'Reject malformed and unsupported reports with a bounded generic error' {
    With-Report {
        param($d,$m,$text)
        foreach ($bad in @('private-fixture','{}',('['+$text+']'),$text.Replace('"schemaVersion":2','"schemaVersion":3'))) {
            [IO.File]::WriteAllText($m,$bad)
            Reject { & $verify $m -Root $d } 'schema-2'
        }
    }
}

Scenario 'Require a VERSION inventory row even for a recomputed reference digest' {
    With-Report {
        param($d,$m,$text)
        . (Join-Path $root 'scripts\ReleaseManifest.Common.ps1')
        $r = $text | ConvertFrom-Json
        $r.files[0].path = 'OTHER'
        $r.contentSha256 = Get-ManifestContentDigest $r.files
        [IO.File]::WriteAllText($m,($r | ConvertTo-Json -Depth 4))
        Reject { & $verify $m -Root $d } 'schema-2'
    }
}
