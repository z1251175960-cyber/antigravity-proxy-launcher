# Validate the manifest root and share the bounded version reader

$gen = Join-Path $root 'scripts\New-ReleaseManifest.ps1'
$sourceDir = Join-Path $temp 'source [one]'
$null = [IO.Directory]::CreateDirectory($sourceDir)
$versionFile = Join-Path $sourceDir 'VERSION'
function Set-TestVersion([string]$Value) { [IO.File]::WriteAllText($versionFile,$Value) }

Scenario 'Resolve literal brackets and trim a normal CRLF version terminator' {
    Set-TestVersion "12.34.56`r`n"
    $r = & $gen -Root $sourceDir | ConvertFrom-Json
    Equal $r.version '12.34.56'
    Equal $r.rootName 'source [one]'
    Equal $r.files[0].path 'VERSION'
}

Scenario 'Reject a nonexistent root rather than falling back to the current directory' {
    Reject { & $gen -Root (Join-Path $temp 'private-fixture') } 'Cannot open manifest root'
}

Scenario 'Reject a file masquerading as the source root' {
    Set-TestVersion '1.2.3'
    Reject { & $gen -Root $versionFile } 'manifest root directory'
}

Scenario 'Fail before writing reports when VERSION cannot be found' {
    $dir = Join-Path $temp 'empty'
    $null = [IO.Directory]::CreateDirectory($dir)
    $report = Join-Path $temp 'missing.json'
    Reject { & $gen -Root $dir -OutputPath $report } 'Cannot read VERSION'
    Check (-not [IO.File]::Exists($report))
}

Scenario 'Do not mistake a directory for version text' {
    $dir = Join-Path $temp 'badroot'
    $null = [IO.Directory]::CreateDirectory((Join-Path $dir 'VERSION'))
    Reject { & $gen -Root $dir } 'regular file'
}

Scenario 'Prevent invalid release text from leaking via errors in either entry point' {
    Set-TestVersion 'private-fixture'
    Reject { & $gen -Root $sourceDir } 'three-part ASCII'
    Reject { Get-LauncherVersion -Root $sourceDir } 'three-part ASCII'
}

Scenario 'Reject decimal glyphs outside the ASCII release tag alphabet' {
    Set-TestVersion ([string][char]0x0661 + '.2.3')
    Reject { & $gen -Root $sourceDir } 'three-part ASCII'
}

Scenario 'Reject incomplete versions, extra fields and embedded line breaks' {
    foreach ($value in @('','1.2','1.2.3.4','1-2-3',"1.2.3`n4.5.6")) {
        Set-TestVersion $value
        Reject { & $gen -Root $sourceDir } 'three-part ASCII'
    }
}

Scenario 'Keep version input bounded even when most of it is whitespace' {
    Set-TestVersion ((' ' * 1020) + '1.2.3')
    Reject { & $gen -Root $sourceDir } '1024-byte'
    Set-TestVersion ((' ' * 1019) + '1.2.3')
    Equal (& $gen -Root $sourceDir | ConvertFrom-Json).version '1.2.3'
}

Scenario 'Use the same decoded version and the exact encoded byte length' {
    [IO.File]::WriteAllText($versionFile,'4.5.6',[Text.Encoding]::Unicode)
    $r = & $gen -Root $sourceDir | ConvertFrom-Json
    Equal $r.version (Get-LauncherVersion $sourceDir)
    Equal $r.files[0].bytes 12
}
