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
