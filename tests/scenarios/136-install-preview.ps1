# Return verified creation and no-write preview results as JSON

$installer = Join-Path $root 'scripts\install-auto.ps1'
$metadataTool = Join-Path $root 'scripts\Get-ShortcutMetadata.ps1'
$app = Join-Path $temp 'Antigravity.exe'
[IO.File]::WriteAllText($app,'test data, never executed')
function Preview([string]$Name,[hashtable]$Extras=@{}) {
    & $installer -ShortcutDirectory $temp -ShortcutName $Name -AsJson -WhatIf @Extras | ConvertFrom-Json
}

Scenario 'Preview installation as a clean JSON document without touching the link' {
    $r = Preview new.lnk
    Equal $r.resultType 'shortcut_install'
    Equal $r.action 'would_create'
    Equal $r.verified $false
    Check (-not [IO.File]::Exists($r.shortcutPath))
}

Scenario 'Do not require an installed application when only previewing the default policy' {
    $r = Preview defaults.lnk
    Equal $r.appChecked $false
    Equal $r.appPathPinned $false
    Equal $r.backupPath $null
}

Scenario 'Verify a supplied app location during preview but do not include its path in the report' {
    $r = Preview pinned.lnk @{AppPath=$app}
    Equal $r.appChecked $true
    Equal $r.appPathPinned $true
    Check (-not $r.PSObject.Properties['appPath'])
}

Scenario 'Reject a missing explicit app even for a no-write preview' {
    Reject { Preview missing.lnk @{AppPath=(Join-Path $temp 'private-fixture\Antigravity.exe')} } 'not found'
    Check (-not [IO.File]::Exists((Join-Path $temp 'missing.lnk')))
}

Scenario 'Require an opt-in before replacing any existing shortcut' {
    $p = Join-Path $temp 'prior.lnk'
    [IO.File]::WriteAllText($p,'preserved')
    Reject { Preview prior.lnk } 'ReplaceExisting'
    Equal ([IO.File]::ReadAllText($p)) 'preserved'
}

Scenario 'Show a literal backup destination without creating it in preview' {
    $p = Join-Path $temp 'proposal.lnk'
    [IO.File]::WriteAllText($p,'existing')
    $r = Preview proposal.lnk @{ReplaceExisting=$true}
    Equal $r.action 'would_replace'
    Equal $r.backupPath ($p+'.bak')
    Check (-not [IO.File]::Exists($r.backupPath))
}

Scenario 'Skip occupied backup slots in a replacement preview' {
    $p = Join-Path $temp 'occupied.lnk'
    foreach ($s in '','.bak','.bak.1') { [IO.File]::WriteAllText(($p+$s),'existing') }
    $r = Preview occupied.lnk @{ReplaceExisting=$true}
    Equal $r.backupPath ($p+'.bak.2')
    Equal $r.existedBefore $true
}

Scenario 'Reject a directory collision even with replacement explicitly selected' {
    $null = [IO.Directory]::CreateDirectory((Join-Path $temp 'folder.lnk'))
    Reject { Preview folder.lnk @{ReplaceExisting=$true} } 'directory'
}

Scenario 'Reopen and verify an isolated real shortcut without launching it' {
    $r = & $installer -AppPath $app -ShortcutName verify.lnk -ShortcutDirectory $temp -AsJson | ConvertFrom-Json
    Equal $r.action 'created'
    Equal $r.verified $true
    Equal $r.appPathPinned $true
    Check ([IO.File]::Exists($r.shortcutPath))
}

Scenario 'Check agreement between independent metadata inspection and the install result' {
    $o = @{ShortcutName='check [1].lnk';ShortcutDirectory=$temp;AsJson=$true}
    $created = & $installer -AppPath $app @o | ConvertFrom-Json
    $readback = & $metadataTool @o | ConvertFrom-Json
    Equal $created.shortcutPath $readback.shortcutPath
    Equal $readback.ownedByProject $true
    Equal $readback.backupCount 0
}
