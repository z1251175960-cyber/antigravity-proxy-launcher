# Fix invisible control characters in Chromium bypass settings

Scenario 'Reject a tab instead of accepting an invisible token boundary' {
    Reject { ConvertTo-ChromiumBypassList "first`tsecond" } 'ChromiumBypassList'
}

Scenario 'Reject an embedded terminal escape and the delete control' {
    foreach ($c in 27,127) { Reject { ConvertTo-ChromiumBypassList ('private-fixture' + [char]$c) } 'ChromiumBypassList' }
}

Scenario 'Reject Unicode line and paragraph separators' {
    foreach ($c in 0x2028,0x2029) { Reject { ConvertTo-ChromiumBypassList ('a' + [char]$c + 'b') } 'ChromiumBypassList' }
}

Scenario 'Treat a list of separators as an explicit invalid setting' {
    Reject { ConvertTo-ChromiumBypassList ' , ; ;, ' } 'at least one token'
}

Scenario 'Retain the first spelling and order for case-insensitive duplicates' {
    Equal (ConvertTo-ChromiumBypassList 'B.test,a.test; b.TEST;A.test') 'B.test;a.test'
}

Scenario 'Leave Chromium local-name and wildcard expressions intact' {
    Equal (ConvertTo-ChromiumBypassList '<local>; *.example.test ,localhost') '<local>;*.example.test;localhost'
}

Scenario 'Keep the port on a bracketed IPv6 bypass entry' {
    Equal (ConvertTo-ChromiumBypassList '[::1]:443;[::1]:80;[::1]:443') '[::1]:443;[::1]:80'
}

Scenario 'Render the normalized list as one child argument including embedded spaces' {
    function Get-ProcessNoProxyValue { 'localhost' }
    $s = New-AntigravityStartInfo -AppPath 'C:\Demo\Antigravity.exe' -ProxyUrl 'http://localhost:80' -ChromiumBypassList 'localhost;two words' -UseChromiumProxy
    Equal (@(Split-WindowsArgumentText $s.Arguments)[0]) '--proxy-bypass-list=localhost;two words'
}

Scenario 'Surface invalid settings as a bypass-specific configuration context' {
    $file = Join-Path $temp 'bypass.json'
    [IO.File]::WriteAllText($file,'{"ChromiumBypassList":"left\u0085right"}')
    $m = Get-LauncherConfigMetadata $file
    Equal $m.errorContext 'bypass_list'
    Equal $m.errorCode 'bypass_list_invalid'
}

Scenario 'Check the bypass field size before allocating token collections' {
    Reject { ConvertTo-ChromiumBypassList ('a' * 32768) } 'ChromiumBypassList.*limit'
    Equal (ConvertTo-ChromiumBypassList 'a; b ;,a') 'a;b'
}
