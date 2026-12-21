# Restore a recognized shortcut command from an archived slot

$install = Join-Path $root 'scripts\install-auto.ps1'
$archive = Join-Path $root 'scripts\uninstall-auto.ps1'
$exe = Join-Path $temp 'Antigravity.exe'
[IO.File]::WriteAllText($exe,'inert icon fixture')
function Save-Archive([string]$Leaf,[hashtable]$Options=@{}) {
    $null = & $install -ShortcutDirectory $temp -ShortcutName $Leaf -AppPath $exe -AsJson @Options
    & $archive -ShortcutDirectory $temp -ShortcutName $Leaf -Archive -AsJson | ConvertFrom-Json
}
function Restore([string]$Leaf,[int]$Index,[hashtable]$Extra=@{}) {
    & $install -ShortcutDirectory $temp -ShortcutName $Leaf -RestoreBackupIndex $Index -AsJson @Extra | ConvertFrom-Json
}

Scenario 'Recreate a recognized shortcut command without consuming its source backup' {
    $a = Save-Archive 'restore.lnk'
    $hash = (Get-FileHash -LiteralPath $a.archivePath).Hash
    $r = Restore 'restore.lnk' 0 @{ExpectedBackupSha256=$hash}
    Equal $r.action 'restored'
    Equal $r.verified $true
    Equal $r.appPathPinned $true
    Equal $r.backupPath $a.archivePath
    Equal (Get-FileHash -LiteralPath $a.archivePath).Hash $hash
    Check ([IO.File]::Exists($r.shortcutPath))
}

Scenario 'Preview a restore without creating a link or asserting ownership' {
    $a = Save-Archive 'preview.lnk'
    $r = Restore 'preview.lnk' 0 @{WhatIf=$true}
    Equal $r.action 'would_restore'
    Equal $r.verified $false
    Equal $r.appChecked $false
    Check (-not [IO.File]::Exists($a.shortcutPath))
    Check ([IO.File]::Exists($a.archivePath))
}

Scenario 'Never restore over a current shortcut even if the archive is still recognized' {
    $a = Save-Archive 'busy.lnk'
    [IO.File]::WriteAllText($a.shortcutPath,'preserve')
    Reject { Restore 'busy.lnk' 0 } 'free shortcut name'
    Equal ([IO.File]::ReadAllText($a.shortcutPath)) 'preserve'
}

Scenario 'Reject missing, empty and irregular backup slots before staging anything' {
    Reject { Restore 'not-found.lnk' 3 } 'restore backup: missing'
    [IO.File]::WriteAllText((Join-Path $temp 'void.lnk.bak'),'')
    Reject { Restore 'void.lnk' 0 } 'restore backup: empty'
    $null = [IO.Directory]::CreateDirectory((Join-Path $temp 'dir.lnk.bak'))
    Reject { Restore 'dir.lnk' 0 } 'restore backup: not_regular'
}

Scenario 'Prevent replacement switches and path overrides during recovery' {
    foreach ($opts in @(@{AppPath=$exe},@{ConfigPath='private-fixture'},@{ReplaceExisting=$true})) {
        Reject { Restore 'override.lnk' 0 $opts } 'cannot be combined'
    }
}

Scenario 'Reject wrong or malformed backup pins before creating any temporary link' {
    $a = Save-Archive 'digest.lnk'
    Reject { Restore 'digest.lnk' 0 @{ExpectedBackupSha256=('a'*64)} } 'SHA-256 mismatch'
    Reject { Restore 'digest.lnk' 0 @{ExpectedBackupSha256='private-fixture'} } '64 hex digits'
    Check (-not [IO.File]::Exists($a.shortcutPath))
}

Scenario 'Refuse an unrelated Windows link even when its backup digest is correct' {
    $path = Join-Path $temp 'foreign.lnk'
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($path)
    $link.TargetPath = $exe
    $link.Arguments = 'private-fixture'
    $link.Save()
    [IO.File]::Move($path,($path+'.bak'))
    $pin = (Get-FileHash -LiteralPath ($path+'.bak')).Hash
    Reject { Restore 'foreign.lnk' 0 @{ExpectedBackupSha256=$pin} } 'unrelated shortcut'
    Check (-not [IO.File]::Exists($path))
    Equal @([IO.Directory]::GetFiles($temp,'.launcher-*.lnk')) @()
}

Scenario 'Preserve the exact profile and executable selections of an archived command' {
    $profileName = Join-Path $temp 'private-fixture.json'
    [IO.File]::WriteAllText($profileName,'{}')
    $a = Save-Archive 'profile.lnk' @{ConfigPath=$profileName}
    $r = Restore 'profile.lnk' 0
    Equal $r.configPathPinned $true
    Equal $r.appPathPinned $true
    $line = (New-Object -ComObject WScript.Shell).CreateShortcut($a.shortcutPath).Arguments
    Equal @(Split-WindowsArgumentText $line | Select-Object -Last 4) @('-ConfigPath',$profileName,'-AppPath',$exe)
}

Scenario 'Select the requested backup suffix rather than guessing which slot is latest' {
    $path = Join-Path $temp 'next.lnk.bak'
    [IO.File]::WriteAllText($path,'unrelated')
    $a = Save-Archive 'next.lnk'
    Equal $a.archivePath ($path+'.1')
    $r = Restore 'next.lnk' 1
    Equal $r.backupPath $a.archivePath
    Equal ([IO.File]::ReadAllText($path)) 'unrelated'
}

Scenario 'Do not carry custom link descriptions from the backup into a fresh launcher link' {
    $path = Join-Path $temp 'custom.lnk'
    $null = & $install -ShortcutDirectory $temp -ShortcutName custom.lnk -AppPath $exe -AsJson
    $shell = New-Object -ComObject WScript.Shell
    $link = $shell.CreateShortcut($path)
    $link.Description = 'private-fixture'
    $link.Save()
    $null = & $archive -ShortcutDirectory $temp -ShortcutName custom.lnk -Archive -AsJson
    $r = Restore 'custom.lnk' 0
    Equal $r.verified $true
    Check ($shell.CreateShortcut($path).Description -ne 'private-fixture')
}
