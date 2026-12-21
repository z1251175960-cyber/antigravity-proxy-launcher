# Offer reversible removal of a verified project shortcut

$installer = Join-Path $root 'scripts\install-auto.ps1'
$uninstaller = Join-Path $root 'scripts\uninstall-auto.ps1'
$dummy = Join-Path $temp 'Antigravity.exe'
[IO.File]::WriteAllText($dummy,'fixture only')
function Own-Link([string]$Leaf) {
    $r = & $installer -AppPath $dummy -ShortcutName $Leaf -ShortcutDirectory $temp -AsJson | ConvertFrom-Json
    $r.shortcutPath
}
function Archive-Link([string]$Leaf,[switch]$Preview) {
    & $uninstaller -Archive -ShortcutDirectory $temp -ShortcutName $Leaf -AsJson -WhatIf:$Preview | ConvertFrom-Json
}

Scenario 'Archive the actual link bytes instead of permanently removing them' {
    $p = Own-Link save.lnk
    $hash = (Get-FileHash -LiteralPath $p).Hash
    $r = Archive-Link save.lnk
    Equal $r.action 'archived'
    Equal $r.archivePath ($p+'.bak')
    Equal (Get-FileHash -LiteralPath $r.archivePath).Hash $hash
    Check (-not [IO.File]::Exists($p))
}

Scenario 'Preview an archive path without moving the owned shortcut' {
    $p = Own-Link preview.lnk
    $r = Archive-Link preview.lnk -Preview
    Equal $r.action 'would_archive'
    Equal $r.archivePath ($p+'.bak')
    Check ([IO.File]::Exists($p) -and -not [IO.File]::Exists($r.archivePath))
}

Scenario 'Never overwrite an earlier backup during removal' {
    $p = Own-Link prior.lnk
    [IO.File]::WriteAllText(($p+'.bak'),'prior')
    $r = Archive-Link prior.lnk
    Equal $r.archivePath ($p+'.bak.1')
    Equal $r.backups @(($p+'.bak'),($p+'.bak.1'))
    Equal ([IO.File]::ReadAllText($p+'.bak')) 'prior'
}

Scenario 'Leave an unrelated shortcut unchanged even when archiving was requested' {
    $p = Join-Path $temp 'foreign.lnk'
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($p)
    $s.TargetPath = $dummy
    $s.Save()
    Reject { Archive-Link foreign.lnk } 'not created'
    Check ([IO.File]::Exists($p))
    Check (-not [IO.File]::Exists($p+'.bak'))
}

Scenario 'Report no action and no planned archive for an absent shortcut' {
    $r = Archive-Link absent.lnk
    Equal $r.action 'none'
    Equal $r.archivePath $null
    Equal $r.backups @()
}

Scenario 'Allow an explicit restore into a free path and recheck ownership' {
    $p = Own-Link restored.lnk
    $r = Archive-Link restored.lnk
    [IO.File]::Move($r.archivePath,$p)
    $meta = & (Join-Path $root 'scripts\Get-ShortcutMetadata.ps1') -ShortcutDirectory $temp -ShortcutName restored.lnk -AsJson | ConvertFrom-Json
    Check ($meta.ownedByProject -and $meta.appPathPinned)
    Equal $meta.backupCount 0
}

Scenario 'Reject a directory named like a shortcut before asking the shell to open it' {
    $folder = Join-Path $temp 'folder.lnk'
    $null = [IO.Directory]::CreateDirectory($folder)
    Reject { Archive-Link folder.lnk } 'regular'
    Check ([IO.Directory]::Exists($folder))
}

Scenario 'Make repeated archival removal idempotent and retain the first backup' {
    $p = Own-Link repeat.lnk
    $null = Archive-Link repeat.lnk
    $next = Archive-Link repeat.lnk
    Equal $next.action 'none'
    Equal $next.backups @(($p+'.bak'))
}

Scenario 'Keep the normal removal preview independent from archive mode' {
    $p = Own-Link ordinary.lnk
    $r = & $uninstaller -ShortcutDirectory $temp -ShortcutName ordinary.lnk -WhatIf -AsJson | ConvertFrom-Json
    Equal $r.action 'would_remove'
    Equal $r.archivePath $null
    Check ([IO.File]::Exists($p))
}

Scenario 'Handle a literal shortcut with bracket characters during archive and listing' {
    $p = Own-Link 'keep [2].lnk'
    $r = Archive-Link 'keep [2].lnk'
    Equal $r.backups @(($p+'.bak'))
    Equal $r.ownedByProject $true
}
