# Compare inventories without opening any filenames from a reference

. (Join-Path $root 'scripts\ReleaseManifest.Common.ps1')
function Row([string]$Key,[object]$Size=1,[string]$Hex=('A'*64)) {
    [pscustomobject]@{path=$Key;bytes=$Size;sha256=$Hex}
}

Scenario 'Recognize an unchanged file list and keep empty detail fields as arrays' {
    $d = Compare-ManifestInventory @((Row 'one')) @((Row 'one')) -IncludePaths
    Equal $d.same $true
    Equal $d.added @()
    Equal $d.removed @()
    Equal $d.changed @()
}

Scenario 'Do not disclose paths in the default change summary' {
    $d = Compare-ManifestInventory @((Row 'base')) @((Row 'base'),(Row 'private-fixture'))
    Equal $d.same $false
    Equal $d.addedCount 1
    Check (($d | ConvertTo-Json) -notmatch 'private-fixture')
}

Scenario 'Detect missing files when the new inventory is empty' {
    $d = Compare-ManifestInventory @((Row 'one'),(Row 'two')) @() -IncludePaths
    Equal $d.removed @('one','two')
    Equal $d.removedCount 2
    Equal $d.changedCount 0
}

Scenario 'Treat a case-only rename as removal followed by addition' {
    $d = Compare-ManifestInventory @((Row 'README')) @((Row 'readme')) -IncludePaths
    Equal $d.removed @('README')
    Equal $d.added @('readme')
    Equal $d.changed @()
}

Scenario 'Report both a size change and a same-size digest change just once' {
    $a = @((Row 'a'),(Row 'b'),(Row 'c'))
    $b = @((Row 'a' 2),(Row 'b' 1 ('F'*64)),(Row 'c'))
    $d = Compare-ManifestInventory $a $b -IncludePaths
    Equal $d.changed @('a','b')
    Equal $d.changedCount 2
    Equal $d.addedCount 0
}

Scenario 'Require strictly increasing paths rather than silently taking the last duplicate' {
    Reject { Get-ManifestIndex @((Row 'a'),(Row 'a' 2)) } 'strictly ordered'
    Reject { Get-ManifestIndex @((Row 'b'),(Row 'a')) } 'strictly ordered'
    Equal (Get-ManifestIndex @((Row 'Z'),(Row 'a'))).Count 2
}

Scenario 'Reject path traversal, host paths and separators that break digest framing' {
    foreach ($s in '','/abs','x\y','../file','a/../b','a/.','a//b','x/','a:b','a|b',"a`nb") {
        Reject { Get-ManifestIndex @((Row $s)) } 'entry path'
    }
}

Scenario 'Forbid type coercion in byte metadata but accept large integer sizes' {
    foreach ($bad in -1,'1',1.1,$false) { Reject { Get-ManifestIndex @((Row 'a' $bad)) } 'byte count' }
    Equal (Get-ManifestIndex @((Row 'big' 4294967296)))['big'].bytes 4294967296
}

Scenario 'Require canonical uppercase per-file hexadecimal metadata' {
    foreach ($hex in @(('a'*64),('A'*63),('1'*65),('X'*64),('A'*64+"`n"))) {
        Reject { Get-ManifestIndex @((Row 'a' 1 $hex)) } 'entry hash'
    }
}

Scenario 'Match an independently calculated schema-2 inventory digest with no CRLF' {
    $rows = @((Row 'VERSION' 8),(Row 'src/a.ps1' 42 ('B'*64)))
    Equal (Get-ManifestContentDigest $rows) 'c3d17e4627a0d058fc8bf2de2076fd74a97b28047465e5784468a33832a7eb42'
}
