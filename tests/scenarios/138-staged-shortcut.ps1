# Verify a staged Windows shortcut before publishing it

$tool = Join-Path $root 'scripts\install-auto.ps1'
$path = Join-Path $temp 'Antigravity.exe'
[IO.File]::WriteAllText($path,'not an executable')
function Install-Fresh([string]$Leaf,[switch]$Replace) {
    & $tool -ShortcutName $Leaf -ShortcutDirectory $temp -ReplaceExisting:$Replace -AppPath $path -AsJson | ConvertFrom-Json
}
function Old-Link([string]$Leaf) {
    $filePath = Join-Path $temp $Leaf
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($filePath)
    $link.TargetPath = $path
    $link.Arguments = '--old'
    $link.Description = 'fixture'
    $link.Save()
    $filePath
}

Scenario 'Publish a new verified link with no leftover staging file' {
    $r = Install-Fresh new.lnk
    Equal $r.action 'created'
    Equal $r.verified $true
    Equal @([IO.Directory]::GetFiles($temp,'.launcher-*.lnk')) @()
}

Scenario 'Preserve the exact previous shortcut bytes under the reported backup path' {
    $p = Old-Link replace.lnk
    $before = (Get-FileHash -LiteralPath $p).Hash
    $r = Install-Fresh replace.lnk -Replace
    Equal $r.action 'replaced'
    Equal (Get-FileHash -LiteralPath $r.backupPath).Hash $before
    Check ((Get-FileHash -LiteralPath $p).Hash -ne $before)
}

Scenario 'Do not inherit arguments or descriptions from a replaced shortcut' {
    $p = Old-Link previous.lnk
    $null = Install-Fresh previous.lnk -Replace
    $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($p)
    Check ($lnk.Arguments -notmatch 'old')
    Check ($lnk.Description -ne 'fixture')
    Equal $lnk.WorkingDirectory (Join-Path $root 'scripts')
}

Scenario 'Protect the original backup when replacing a second time' {
    $p = Old-Link twice.lnk
    $first = Install-Fresh twice.lnk -Replace
    $hash = (Get-FileHash -LiteralPath $first.backupPath).Hash
    $second = Install-Fresh twice.lnk -Replace
    Equal $second.backupPath ($p+'.bak.1')
    Equal (Get-FileHash -LiteralPath $first.backupPath).Hash $hash
}

Scenario 'Keep an unknown prior file recoverable even if it was not a readable shortcut' {
    $p = Join-Path $temp 'legacy.lnk'
    [IO.File]::WriteAllText($p,'previous fixture')
    $r = Install-Fresh legacy.lnk -Replace
    Equal ([IO.File]::ReadAllText($r.backupPath)) 'previous fixture'
    Equal $r.verified $true
}

Scenario 'Do not consume a backup name during a preview of a staged installation' {
    $p = Old-Link dry.lnk
    $before = (Get-FileHash -LiteralPath $p).Hash
    $r = & $tool -ShortcutDirectory $temp -ShortcutName dry.lnk -ReplaceExisting -WhatIf -AsJson | ConvertFrom-Json
    Equal (Get-FileHash -LiteralPath $p).Hash $before
    Check (-not [IO.File]::Exists($r.backupPath))
    Equal $r.verified $false
}

Scenario 'Keep a locked existing shortcut intact and remove only the staging file on failure' {
    $p = Old-Link locked.lnk
    $before = (Get-FileHash -LiteralPath $p).Hash
    $lock = [IO.File]::Open($p,'Open','ReadWrite','None')
    $failed = $false
    try { $null = Install-Fresh locked.lnk -Replace } catch { $failed = $true } finally { $lock.Dispose() }
    Check $failed
    Equal (Get-FileHash -LiteralPath $p).Hash $before
    Equal @([IO.Directory]::GetFiles($temp,'.launcher-*.lnk')) @()
}

Scenario 'Keep similarly named user files outside staging cleanup' {
    $other = Join-Path $temp '.launcher-user-example.lnk'
    [IO.File]::WriteAllText($other,'unrelated')
    $null = Install-Fresh unrelated.lnk
    Equal ([IO.File]::ReadAllText($other)) 'unrelated'
}

Scenario 'Install into a folder with brackets without touching a neighboring folder' {
    $dir = Join-Path $temp 'Links [2]'
    $null = [IO.Directory]::CreateDirectory($dir)
    $r = & $tool -AppPath $path -ShortcutDirectory $dir -ShortcutName only.lnk -AsJson | ConvertFrom-Json
    Equal $r.shortcutPath (Join-Path $dir 'only.lnk')
    Equal @([IO.Directory]::GetFiles($dir)).Count 1
}

Scenario 'Leave an existing shortcut unchanged after a preparation error' {
    $p = Old-Link badapp.lnk
    $before = (Get-FileHash -LiteralPath $p).Hash
    Reject { & $tool -ShortcutDirectory $temp -ShortcutName badapp.lnk -ReplaceExisting -AppPath 'bad.exe' } 'absolute path'
    Equal (Get-FileHash -LiteralPath $p).Hash $before
    Check (-not [IO.File]::Exists($p+'.bak'))
}
