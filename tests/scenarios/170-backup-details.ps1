# Inspect individual shortcut backup slots and their digests

$tool = Join-Path $root 'scripts\Get-ShortcutMetadata.ps1'
function Target([string]$Name) { Join-Path $temp ($Name+'.lnk') }
function Details([string]$Name) {
    & $tool -ShortcutDirectory $temp -ShortcutName ($Name+'.lnk') -IncludeBackupDetails -AsJson | ConvertFrom-Json
}

Scenario 'Expose slot zero and hash the original bytes without relying on shortcut ownership' {
    $t = Target 'first'
    [IO.File]::WriteAllText(($t+'.bak'),'old shortcut')
    $r = Get-ShortcutBackupRecord $t 0
    Equal $r.index 0
    Equal $r.state 'readable'
    Equal $r.bytes 12
    Equal $r.sha256 (Get-FileHash -LiteralPath ($t+'.bak')).Hash.ToLowerInvariant()
    Check ($r.lastWriteTimeUtc -match 'Z$')
}

Scenario 'Look up a numbered backup by suffix rather than its position in a sparse list' {
    $t = Target 'sparse'
    [IO.File]::WriteAllText(($t+'.bak.17'),'17')
    Equal (Get-ShortcutBackupRecord $t 17).path ($t+'.bak.17')
    Equal (Get-ShortcutBackupRecord $t 1).state 'missing'
    Equal (Get-ShortcutBackupRecord $t 0).sha256 $null
}

Scenario 'Keep directory lookalikes out of the restore inventory' {
    $t = Target 'folders'
    $null = [IO.Directory]::CreateDirectory($t+'.bak')
    Equal (Get-ShortcutBackupRecord $t 0).state 'not_regular'
    Equal (Details 'folders').backupDetails @()
}

Scenario 'Report an empty backup without presenting a usable digest' {
    $t = Target 'empty'
    [IO.File]::WriteAllText(($t+'.bak'),'')
    $r = Get-ShortcutBackupRecord $t 0
    Equal $r.state 'empty'
    Equal $r.bytes 0
    Equal $r.sha256 $null
}

Scenario 'Avoid reading arbitrary large files that happen to have a backup name' {
    $t = Target 'large'
    [IO.File]::WriteAllBytes(($t+'.bak.1000'),[byte[]]::new(1048577))
    $r = (Details 'large').backupDetails[0]
    Equal $r.index 1000
    Equal $r.state 'too_large'
    Equal $r.sha256 $null
}

Scenario 'Keep an exclusive lock from failing the whole metadata report' {
    $t = Target 'locked'
    $s = [IO.File]::Create($t+'.bak')
    try { Equal (Details 'locked').backupDetails[0].state 'unreadable' }
    finally { $s.Dispose() }
    Equal (Details 'locked').backupDetails[0].state 'empty'
}

Scenario 'Only calculate optional backup digests when explicitly requested' {
    $t = Target 'basic'
    [IO.File]::WriteAllText(($t+'.bak'),'private-fixture')
    $r = & $tool -ShortcutDirectory $temp -ShortcutName basic.lnk -AsJson | ConvertFrom-Json
    Equal $r.backupCount 1
    Check (-not $r.PSObject.Properties['backupDetails'])
}

Scenario 'Retain stable numeric order across gaps, including the unnumbered original' {
    $t = Target 'order'
    foreach ($tail in '.bak.11','.bak.2','.bak','.bak.3') { [IO.File]::WriteAllText(($t+$tail),'data') }
    $r = Details 'order'
    Equal @($r.backupDetails | ForEach-Object { $_.index }) @(0,2,3,11)
    Equal $r.backupCount 4
}

Scenario 'Ignore noncanonical numbered backups and preserve wildcard-like names literally' {
    $t = Target 'brackets [A]'
    foreach ($tail in '.bak.01','.bak.0','.bak.1001','.bak.1') { [IO.File]::WriteAllText(($t+$tail),'data') }
    $r = Details 'brackets [A]'
    Equal $r.backupCount 1
    Equal $r.backupDetails[0].index 1
}

Scenario 'Provide a fresh content hash after an equal-length file replacement' {
    $t = Target 'changed'
    [IO.File]::WriteAllText(($t+'.bak'),'AAAA')
    $old = (Details 'changed').backupDetails[0]
    [IO.File]::WriteAllText(($t+'.bak'),'BBBB')
    $new = (Details 'changed').backupDetails[0]
    Equal $old.bytes $new.bytes
    Check ($old.sha256 -cne $new.sha256)
}
