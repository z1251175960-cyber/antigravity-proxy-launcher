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
