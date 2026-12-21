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
