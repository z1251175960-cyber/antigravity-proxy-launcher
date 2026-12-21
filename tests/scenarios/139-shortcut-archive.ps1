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
