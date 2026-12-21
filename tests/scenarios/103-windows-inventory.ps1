# Fix disabled and malformed Windows proxy settings participating in discovery

function From-Settings($Server,$Enabled = 1) {
    function Get-ItemProperty { [pscustomobject]@{ProxyEnable=$Enabled; ProxyServer=$Server} }
    Get-WindowsProxyCandidates
}

Scenario 'Interpret the string zero as disabled rather than truthy' {
    foreach ($flag in '0',0,$false) { Equal @(From-Settings 'localhost:9898' $flag) @() }
}

Scenario 'Recognize enabled boolean, DWORD and textual registry representations' {
    foreach ($flag in '1',1,([uint32]1),$true) { Equal (From-Settings 'localhost:7777' $flag).Port 7777 }
}

Scenario 'Fail closed on null, unknown and composite enable flags' {
    foreach ($flag in $null,'disabled',2,-1,'true',@('1','0')) { Equal @(From-Settings 'localhost:7777' $flag) @() }
}

Scenario 'Keep compatibility with a snapshot that has no ProxyEnable property' {
    function Get-ItemProperty { [pscustomobject]@{ProxyServer='localhost:80'} }
    Equal (Get-WindowsProxyCandidates).Source 'Windows proxy (http)'
}

Scenario 'Do not coerce a registry multi-string into a single proxy URL' {
    Equal @(From-Settings @('localhost:8888')) @()
    Equal @(From-Settings $null) @()
}

Scenario 'Retain valid local items after malformed, remote or unsupported sections' {
    $r = @(From-Settings 'ftp=localhost:20;http=invalid;http=outside.invalid:80;;socks=[::1]:1080')
    Equal $r.Count 1
    Equal (Get-ProxyCandidateIdentity $r[0]) 'socks5://[::1]:1080'
}

Scenario 'Allow spaces around a protocol assignment without relaxing URL syntax' {
    $r = @(From-Settings ' HTTPS = localhost:444 ; http = 127.0.0.1:88 ')
    Equal @($r.Port) @(444,88)
    Equal $r[0].Uri.Scheme 'https'
}

Scenario 'Prefer an explicitly typed endpoint over the Windows protocol label' {
    $r = From-Settings 'https=http://localhost:1080'
    Equal $r.Source 'Windows proxy (https)'
    Equal $r.Uri.Scheme 'http'
}

Scenario 'Reject Unicode separator characters before trimming a Windows list part' {
    $r = @(From-Settings ('http=localhost:8888'+[char]0x2028+';localhost:7777'))
    Equal @($r.Port) @(7777)
}

Scenario 'Do not print a registry exception or turn it into a candidate' {
    function Get-ItemProperty { throw 'private-fixture' }
    $rows = @(Get-WindowsProxyCandidates -Verbose 4>&1)
    Check (("$rows" -notmatch 'private-fixture') -and ("$rows" -match 'unavailable'))
    Equal @(Get-WindowsProxyCandidates) @()
}
