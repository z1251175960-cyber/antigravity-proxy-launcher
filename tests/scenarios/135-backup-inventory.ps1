# Fix shortcut backup lists including unrelated files and missing previews

function New-Inventory([string]$Name,[string[]]$Suffixes) {
    $path = Join-Path $temp $Name
    foreach ($suffix in $Suffixes) { [IO.File]::WriteAllText(($path+$suffix),'fixture') }
    $path
}

Scenario 'Treat brackets and regex punctuation in the shortcut name as literal characters' {
    $p = New-Inventory 'A[1]+.lnk' @('.bak')
    $null = New-Inventory 'A1+.lnk' @('.bak')
    Equal @(Get-ShortcutBackupFiles $p) @(($p+'.bak'))
}

Scenario 'Sort numbered backup slots numerically and keep the unnumbered one first' {
    $p = New-Inventory 'numeric.lnk' @('.bak.11','.bak.2','.bak','.bak.1')
    Equal @(Get-ShortcutBackupFiles $p) @(($p+'.bak'),($p+'.bak.1'),($p+'.bak.2'),($p+'.bak.11'))
}

Scenario 'Ignore unrelated backup extensions and temporary suffixes' {
    $p = New-Inventory 'notes.lnk' @('.bak-old','.backup','.bak.txt','.bak.2.tmp','.bak2')
    Equal @(Get-ShortcutBackupFiles $p) @()
}

Scenario 'Match only canonical numeric slots within the actual allocator range' {
    $p = New-Inventory 'slots.lnk' @('.bak.0','.bak.01','.bak.1000','.bak.1001','.bak.-1')
    Equal @(Get-ShortcutBackupFiles $p) @(($p+'.bak.1000'))
}

Scenario 'Do not list a directory that happens to occupy a backup name' {
    $p = Join-Path $temp 'directory.lnk'
    $null = [IO.Directory]::CreateDirectory($p+'.bak')
    Equal @(Get-ShortcutBackupFiles $p) @()
    Equal (Get-UniqueBackupPath $p) ($p+'.bak.1')
}

Scenario 'Return the first unused slot without overwriting a later numbered backup' {
    $p = New-Inventory 'gap.lnk' @('.bak','.bak.1','.bak.3')
    Equal (Get-UniqueBackupPath $p) ($p+'.bak.2')
    Equal ([IO.File]::ReadAllText($p+'.bak.3')) 'fixture'
}

Scenario 'Include hidden backups without changing their attributes' {
    $p = New-Inventory 'hidden.lnk' @('.bak')
    $b = $p+'.bak'
    try {
        [IO.File]::SetAttributes($b,[IO.FileAttributes]::Hidden)
        Equal @(Get-ShortcutBackupFiles $p) @($b)
        Check ([bool]([IO.File]::GetAttributes($b) -band [IO.FileAttributes]::Hidden))
    } finally { [IO.File]::SetAttributes($b,[IO.FileAttributes]::Normal) }
}

Scenario 'Show retained backups in shortcut metadata even without the original link' {
    $p = New-Inventory 'metadata.lnk' @('.bak.1')
    $r = & (Join-Path $root 'scripts\Get-ShortcutMetadata.ps1') -ShortcutDirectory $temp -ShortcutName metadata.lnk -AsJson | ConvertFrom-Json
    Equal $r.exists $false
    Equal $r.backupCount 1
    Equal $r.backups @(($p+'.bak.1'))
}

Scenario 'Report retained backups in JSON when removal has nothing to do' {
    $p = New-Inventory 'orphan.lnk' @('.bak','.bak.2')
    $r = & (Join-Path $root 'scripts\uninstall-auto.ps1') -ShortcutDirectory $temp -ShortcutName orphan.lnk -AsJson -WhatIf | ConvertFrom-Json
    Equal $r.action 'none'
    Equal $r.backups @(($p+'.bak'),($p+'.bak.2'))
}

Scenario 'List existing backups on an owned shortcut removal preview without touching files' {
    $p = New-Inventory 'owned.lnk' @('.bak.1','.bak.old')
    $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($p)
    $lnk.TargetPath = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $lnk.Arguments = Get-AutoShortcutArguments (Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1')
    $lnk.Save()
    $r = & (Join-Path $root 'scripts\uninstall-auto.ps1') -ShortcutDirectory $temp -ShortcutName owned.lnk -AsJson -WhatIf | ConvertFrom-Json
    Equal $r.action 'would_remove'
    Equal $r.backups @(($p+'.bak.1'))
    Check ([IO.File]::Exists($p) -and [IO.File]::Exists($p+'.bak.old'))
}
