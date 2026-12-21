# Fix one malformed TCP record discarding an entire listener snapshot

function Row($IP = '127.0.0.1', $Port = 7777, $Owner = 25) {
    [pscustomobject]@{LocalAddress=$IP;LocalPort=$Port;OwningProcess=$Owner}
}

Scenario 'Keep valid neighbors when a TCP row lacks required properties' {
    function Get-NetTCPConnection { Row; [pscustomobject]@{LocalPort=1}; Row '::1' 8888 }
    $r = @(Get-LocalTcpListeners)
    Equal @($r.LocalPort) @(7777,8888)
}

Scenario 'Skip malformed owner fields without coercing them to system PIDs' {
    foreach ($id in 0,-1,'+42','3.5',4294967295,'two') {
        Equal @(ConvertTo-LocalListenerRow (Row -Owner $id)) @()
    }
}

Scenario 'Filter each requested port only after parsing it as an integer' {
    function Get-NetTCPConnection { Row -Port 1; Row -Port '65535'; Row -Port 65536 }
    $r = @(Get-LocalTcpListeners -LocalPort 65535)
    Equal $r.Count 1
    Equal $r[0].LocalPort 65535
}

Scenario 'Normalize IPv4-mapped loopback and wildcard addresses consistently' {
    Equal (ConvertTo-LocalListenerRow (Row '::ffff:127.0.0.1')).LocalAddress '127.0.0.1'
    Equal (ConvertTo-LocalListenerRow (Row '::ffff:0.0.0.0')).LocalAddress '0.0.0.0'
    Equal @(ConvertTo-LocalListenerRow (Row '::ffff:192.0.2.1')) @()
}

Scenario 'Reject abbreviated all-numeric local addresses in listener snapshots' {
    foreach ($ip in '127.1','127.0.01.1','127.0.0.1 ',' 127.0.0.1') {
        Equal @(ConvertTo-LocalListenerRow (Row $ip)) @()
    }
    Equal (ConvertTo-LocalListenerRow (Row '127.0.0.2')).LocalAddress '127.0.0.2'
}

Scenario 'Require unambiguous IPv4 notation in raw netstat output as well' {
    Equal (ConvertFrom-NetstatListenerLine 'TCP 127.1:7890 0.0.0.0:0 LISTEN 25') $null
    Equal (ConvertFrom-NetstatListenerLine 'TCP 127.0.0.1:7890 0.0.0.0:0 LISTEN 25').OwningProcess 25
}

Scenario 'Refuse a netstat record assembled from multiple output lines' {
    Equal (ConvertFrom-NetstatListenerLine "TCP 127.0.0.1:7890 0.0.0.0:0`nLISTENING 25") $null
    Equal (ConvertFrom-NetstatListenerLine "TCP`t[::1]:80`t[::]:0`tLISTEN`t1").LocalAddress '::1'
}

Scenario 'Skip inaccessible CIM fields without discarding a later valid observation' {
    $bad = Row
    $bad | Add-Member ScriptProperty LocalPort { throw 'private-fixture' } -Force
    function Get-NetTCPConnection { $bad; Row -Owner 77 }
    $r = @(Get-LocalTcpListeners)
    Equal $r.Count 1
    Equal $r[0].OwningProcess 77
}

Scenario 'Avoid looking up an unrelated port when candidates share an address' {
    function Get-NetTCPConnection { Row -Port 20; Row -Port 21; Row -Port 22 }
    Equal @(Get-LocalTcpListeners -LocalPort 99) @()
    Equal (Get-LocalTcpListeners -LocalPort 21).LocalPort 21
}

Scenario 'Reject invalid port filters before querying Windows' {
    function Get-NetTCPConnection { throw 'private-fixture' }
    Reject { Get-LocalTcpListeners -LocalPort -1 } 'LocalPort'
    Reject { Get-LocalTcpListeners -LocalPort 65536 } 'LocalPort'
}
