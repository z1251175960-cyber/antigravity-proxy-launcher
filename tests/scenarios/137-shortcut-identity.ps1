# Explain shortcut ownership without exposing command lines

$launcherPath = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$target = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
$baseLine = Get-AutoShortcutArguments $launcherPath
function Inspect-Link([string]$Text, [string]$Exe=$target) {
    $s = [pscustomobject]@{TargetPath=$Exe;Arguments=$Text}
    $r = Get-AutoShortcutOwnership $s $launcherPath
    Equal (Test-AutoShortcutOwnership $s $launcherPath) $r.owned
    Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
    $r
}

Scenario 'Recognize an original automatic shortcut without requiring a pinned application' {
    $d = Inspect-Link $baseLine
    Equal $d.owned $true
    Equal $d.reason 'launcher_match'
    Equal $d.appPathPinned $false
}

Scenario 'Keep ownership recognition possible after the pinned app was uninstalled' {
    $line = Get-AutoShortcutArguments $launcherPath 'C:\private-fixture gone\Antigravity.exe'
    $d = Inspect-Link $line
    Check ($d.owned -and $d.appPathPinned)
}

Scenario 'Report a different host executable separately from an argument mismatch' {
    $d = Inspect-Link $baseLine 'C:\private-fixture\other.exe'
    Equal $d.reason 'different_target'
    Equal $d.owned $false
}

Scenario 'Reject arbitrary unrelated command tails without publishing them' {
    $d = Inspect-Link ($baseLine+' -Other private-fixture')
    Equal $d.reason 'different_arguments'
    Equal $d.owned $false
}

Scenario 'Reject a noncanonical pinned path with traversal components' {
    $line = Get-AutoShortcutArguments $launcherPath 'C:\private-fixture\..\Antigravity.exe'
    Equal (Inspect-Link $line).reason 'invalid_app_path'
}

Scenario 'Require canonical Windows quoting rather than trimming arbitrary quotation marks' {
    $d = Inspect-Link ($baseLine+' -AppPath ""C:\private-fixture\Antigravity.exe""')
    Equal $d.owned $false
    Equal $d.appPathPinned $false
}

Scenario 'Treat an unreadable shortcut object as unowned' {
    $d = Get-AutoShortcutOwnership ([pscustomobject]@{TargetPath=$target}) $launcherPath
    Equal $d.reason 'unreadable'
    Equal $d.owned $false
}

Scenario 'Do not authorize an identical launcher filename from a different checkout' {
    $other = Join-Path $temp 'private-fixture\Start-AntigravityWithCurrentProxy.ps1'
    $d = Inspect-Link (Get-AutoShortcutArguments $other)
    Equal $d.reason 'different_arguments'
    Equal $d.owned $false
}

Scenario 'Report an absent link separately from an unreadable one' {
    $o = & (Join-Path $root 'scripts\Get-ShortcutMetadata.ps1') -ShortcutDirectory $temp -ShortcutName none.lnk -AsJson | ConvertFrom-Json
    Equal $o.ownershipReason 'missing'
    Equal $o.appPathPinned $false
}

Scenario 'Read back a pinned shortcut without printing the application path' {
    $path = Join-Path $temp 'pinned.lnk'
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($path)
    $link.TargetPath = $target
    $link.Arguments = Get-AutoShortcutArguments $launcherPath 'C:\private-fixture folder\Antigravity.exe'
    $link.Save()
    $raw = & (Join-Path $root 'scripts\Get-ShortcutMetadata.ps1') -ShortcutDirectory $temp -ShortcutName pinned.lnk -AsJson
    $r = $raw | ConvertFrom-Json
    Check ($r.ownedByProject -and $r.appPathPinned)
    Equal $r.ownershipReason 'launcher_match'
    Check ("$raw" -notmatch 'private-fixture')
}
