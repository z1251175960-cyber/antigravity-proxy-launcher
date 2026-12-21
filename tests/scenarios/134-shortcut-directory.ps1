# Support non-desktop shortcut locations with literal Windows filename checks

$bin = Join-Path $root 'scripts'
$folder = Join-Path $temp 'links [1]'
$null = [IO.Directory]::CreateDirectory($folder)
$leafName = 'Antigravity [Auto].lnk'
$choice = @{ShortcutDirectory=$folder;ShortcutName=$leafName}

Scenario 'Resolve a literal non-desktop directory and bracketed shortcut name' {
    Equal (Get-DesktopShortcutPath @choice) ([IO.Path]::Combine($folder,$leafName))
    Check (-not [IO.File]::Exists((Get-DesktopShortcutPath @choice)))
}
