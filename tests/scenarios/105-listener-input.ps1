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
