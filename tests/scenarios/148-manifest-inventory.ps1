# Cover hidden source files and bind hashes to the measured stream

$generate = Join-Path $root 'scripts\New-ReleaseManifest.ps1'
function Sample-Tree([string[]]$Paths) {
    $tree = Join-Path $temp ([guid]::NewGuid().ToString('N'))
    foreach ($rel in (@('VERSION') + $Paths)) {
        $f = Join-Path $tree $rel
        $null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($f))
        [IO.File]::WriteAllText($f,'1.0.0')
    }
    $tree
}
function Paths-In([string]$Where) {
    $r = & $generate -Root $Where | ConvertFrom-Json
    foreach ($f in $r.files) { $f.path }
}

Scenario 'Include a legitimate hidden runtime source in the manifest' {
    $dir = Sample-Tree @('helper.ps1')
    [IO.File]::SetAttributes((Join-Path $dir 'helper.ps1'),'Hidden')
    Equal @(Paths-In $dir) @('VERSION','helper.ps1')
}

Scenario 'Descend through hidden workflow folders without entering Git object storage' {
    $dir = Sample-Tree @('.github/workflows/ci.yml','.git/objects/private-fixture')
    [IO.File]::SetAttributes((Join-Path $dir '.github'),'Hidden')
    Equal @(Paths-In $dir) @('.github/workflows/ci.yml','VERSION')
}

Scenario 'Exclude environment files at any depth without excluding similar source names' {
    $dir = Sample-Tree @('.env','.env.production','src/.ENV.local','src/.environment','src/env.ps1')
    Equal @(Paths-In $dir) @('VERSION','src/.environment','src/env.ps1')
}

Scenario 'Skip private named settings and shortcut files without hiding the example configuration' {
    $dir = Sample-Tree @('launcher.local.json','x/LAUNCHER.LOCAL.JSON','launcher.example.json','x/user.LNK','x/user.lnk.txt')
    Equal @(Paths-In $dir) @('VERSION','launcher.example.json','x/user.lnk.txt')
}

Scenario 'Distinguish reserved output directories from ordinary filenames and near matches' {
    $dir = Sample-Tree @('OutPut/tmp','x/output/release.zip','outputs/info','x/output.txt','out/output')
    Equal @(Paths-In $dir) @('VERSION','out/output','outputs/info','x/output.txt')
}

Scenario 'Filter numbered backup files and legacy test launchers without treating infixes as extensions' {
    $dir = Sample-Tree @('copy.bak.12','copy.BAK','copy.bak.md','try.test.vbs','try.test.vbs.md')
    Equal @(Paths-In $dir) @('VERSION','copy.bak.md','try.test.vbs.md')
}

Scenario 'Include zero-byte source files with the correct empty digest' {
    $dir = Sample-Tree @('empty')
    [IO.File]::WriteAllBytes((Join-Path $dir 'empty'),[byte[]]::new(0))
    $r = & $generate -Root $dir | ConvertFrom-Json
    Equal $r.files[1].bytes 0
    Equal $r.files[1].sha256 'E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855'
}

Scenario 'Read literal binary content without newline or text conversion' {
    $dir = Sample-Tree @('binary[01]')
    $path = Join-Path $dir 'binary[01]'
    [IO.File]::WriteAllBytes($path,[byte[]]@(0,255,13,10,1))
    $r = & $generate -Root $dir | ConvertFrom-Json
    Equal $r.files[1].bytes 5
    Equal $r.files[1].sha256 (Get-FileHash -LiteralPath $path).Hash
}

Scenario 'Fail on a locked source without writing a partial manifest or exposing its filename' {
    $dir = Sample-Tree @('private-fixture')
    $dest = Join-Path $temp 'locked.json'
    $s = [IO.File]::Open((Join-Path $dir 'private-fixture'),'Open','Read','None')
    try { Reject { & $generate -Root $dir -OutputPath $dest } 'complete manifest entry' }
    finally { $s.Dispose() }
    Check (-not [IO.File]::Exists($dest))
    Equal @(Paths-In $dir) @('VERSION','private-fixture')
}

Scenario 'Remove checkout location and modification time from the content digest' {
    $a = Sample-Tree @('src/item')
    $b = Sample-Tree @('src/item')
    [IO.File]::SetLastWriteTimeUtc((Join-Path $b 'src/item'),[datetime]'2005-01-01')
    $left = & $generate -Root $a | ConvertFrom-Json
    $right = & $generate -Root $b | ConvertFrom-Json
    Check ($left.rootName -cne $right.rootName)
    Equal $left.contentSha256 $right.contentSha256
}
