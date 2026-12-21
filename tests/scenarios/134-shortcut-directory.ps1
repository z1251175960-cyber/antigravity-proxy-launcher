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

Scenario 'Reject superscript DOS device aliases and composite extensions' {
    foreach ($d in 0xb9,0xb2,0xb3) {
        foreach ($p in 'COM','LPT') { Reject { Get-DesktopShortcutPath ($p+[char]$d+'.auto.lnk') $folder } 'ShortcutName' }
    }
}

Scenario 'Protect against a device basename padded before its extension' {
    foreach ($v in 'NUL .lnk','aux  .custom.lnk','prn.lnk','CON.notes.lnk') {
        Reject { Get-DesktopShortcutPath $v $folder } 'ShortcutName'
    }
}

Scenario 'Handle a missing shortcut directory without creating it or printing its name' {
    $missing = Join-Path $temp 'private-fixture'
    Reject { Get-DesktopShortcutPath $leafName $missing } 'ShortcutDirectory'
    Check (-not [IO.Directory]::Exists($missing))
}

Scenario 'Reject a file or a non-filesystem provider in place of the destination folder' {
    $file = Join-Path $temp 'file.txt'
    [IO.File]::WriteAllText($file,'fixture')
    Reject { Get-DesktopShortcutPath $leafName $file } 'ShortcutDirectory'
    Reject { Get-DesktopShortcutPath $leafName 'Env:PATH' } 'ShortcutDirectory'
}

Scenario 'Reject empty visible basenames and overlong Windows leaf names' {
    foreach ($v in '...lnk',' . .lnk',(('x'*252)+'.lnk')) { Reject { Get-DesktopShortcutPath $v $folder } 'ShortcutName' }
    Equal ([IO.Path]::GetFileName((Get-DesktopShortcutPath 'COM10.LNK' $folder))) 'COM10.LNK'
}

Scenario 'Keep Windows separators and drive syntax out of the shortcut name' {
    foreach ($bad in 'D:other.lnk','.\nested.lnk','Dir/a.lnk','..\.lnk','other.lnk:payload.lnk') { Reject { Get-DesktopShortcutPath $bad $folder } 'ShortcutName' }
}

Scenario 'Use the exact requested folder for metadata even if the shortcut is absent' {
    $r = & (Join-Path $bin 'Get-ShortcutMetadata.ps1') @choice -AsJson | ConvertFrom-Json
    Equal $r.shortcutPath (Join-Path $folder $leafName)
    Equal $r.exists $false
}

Scenario 'Preview a custom installation without creating files in the target folder' {
    # ShouldProcess writes WhatIf via the host, outside stream 6.
    $engine = (Get-Process -Id $PID).Path
    $log = & $engine -NoProfile -NonInteractive -ExecutionPolicy Bypass -File (Join-Path $bin 'install-auto.ps1') -ShortcutDirectory $folder -ShortcutName $leafName -WhatIf
    Equal $LASTEXITCODE 0
    Check ("$log".Contains($leafName))
    Equal @([IO.Directory]::EnumerateFiles($folder)) @()
}

Scenario 'Keep uninstall preview scoped to the same empty directory' {
    $r = & (Join-Path $bin 'uninstall-auto.ps1') @choice -WhatIf -AsJson | ConvertFrom-Json
    Equal $r.action 'none'
    Equal $r.shortcutPath (Join-Path $folder $leafName)
}
