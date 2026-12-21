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
