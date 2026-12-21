# Encode an explicit profile in a canonical shortcut command

$launcher = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$psHost = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
$profilePath = 'D:\private-fixture files\team [1].json'
$appPath = 'D:\private-fixture app\Antigravity.exe'
function Owner([string]$Line) {
    $result = Get-AutoShortcutOwnership ([pscustomobject]@{TargetPath=$psHost;Arguments=$Line}) $launcher
    Check (($result | ConvertTo-Json) -notmatch 'private-fixture')
    $result
}

Scenario 'Let a profile choose its own proxy instead of silently forcing automatic discovery' {
    $line = Get-AutoShortcutArguments -Launcher $launcher -ConfigPath $profilePath
    $tokens = @(Split-WindowsArgumentText $line)
    Equal $tokens.Count 8
    Equal $tokens[6] '-ConfigPath'
    Equal $tokens[7] $profilePath
    Check ($tokens -notcontains '-Proxy')
}

Scenario 'Recognize a canonical profile without touching its file or exposing the path' {
    $r = Owner (Get-AutoShortcutArguments $launcher -ConfigPath $profilePath)
    Equal $r.configPathPinned $true
    Equal $r.appPathPinned $false
    Equal $r.owned $true
}

Scenario 'Round-trip simultaneous executable and profile pins including spaces and brackets' {
    $line = Get-AutoShortcutArguments $launcher $appPath $profilePath
    $r = Owner $line
    Equal $r.configPathPinned $true
    Equal $r.appPathPinned $true
    Equal $r.reason 'launcher_match'
    Equal @(Split-WindowsArgumentText $line | Select-Object -Last 2) @('-AppPath',$appPath)
}

Scenario 'Keep the existing auto shortcut argument bytes and ownership flags' {
    $legacy = Get-AutoShortcutArguments $launcher
    Check ($legacy.EndsWith(' -Proxy Auto'))
    Equal (Owner $legacy).configPathPinned $false
    Equal (Owner $legacy).owned $true
}

Scenario 'Reject relative paths, alternate streams and paths containing traversal components' {
    foreach ($path in '.\mine.json','D:mine.json','D:\..\mine.json','D:\dir.\mine.json','D:\mine:other.json') {
        Reject { Get-AutoShortcutArguments $launcher -ConfigPath $path } 'local absolute JSON'
    }
}

Scenario 'Require a local literal JSON filename without environment expansion or quotes' {
    foreach ($path in '\\server\share\mine.json','D:\data.txt','D:\%TEMP%\mine.json','D:\bad".json',"D:\bad`n.json") {
        Equal (Test-ShortcutProfileName $path) $false
    }
    Equal (Test-ShortcutProfileName 'E:\Team A\desk.JSON') $true
}

Scenario 'Refuse unrecognized extra switches appended to a profile shortcut' {
    $line = Get-AutoShortcutArguments $launcher -ConfigPath $profilePath
    Equal (Owner ($line+' -Proxy Auto')).owned $false
    Equal (Owner ($line+' -SkipWindowCheck')).owned $false
}

Scenario 'Do not authorize an alternate executable or a launcher from a different checkout' {
    $line = Get-AutoShortcutArguments 'D:\other\start.ps1' -ConfigPath $profilePath
    Equal (Owner $line).owned $false
    $bad = Get-AutoShortcutArguments $launcher 'D:\other.exe' $profilePath
    Equal (Owner $bad).reason 'invalid_app_path'
}

Scenario 'Reject a profile path replaced with an option-like relative value' {
    $line = Get-AutoShortcutArguments $launcher -ConfigPath 'D:\mine.json'
    $r = Owner ($line.Replace('D:\mine.json','-NoConfig'))
    Equal $r.owned $false
    Equal $r.reason 'invalid_profile_path'
}

Scenario 'Require the canonical command even when redundant quoting gives identical tokens' {
    $line = Get-AutoShortcutArguments $launcher -ConfigPath 'D:\mine.json'
    $alias = $line.Replace('D:\mine.json','"D:\mine.json"')
    Equal @(Split-WindowsArgumentText $alias) @(Split-WindowsArgumentText $line)
    Equal (Owner $alias).owned $false
}
