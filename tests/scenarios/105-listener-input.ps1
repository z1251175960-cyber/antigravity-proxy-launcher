# Fix one malformed TCP record discarding an entire listener snapshot

function Row($IP = '127.0.0.1', $Port = 7777, $Owner = 25) {
    [pscustomobject]@{LocalAddress=$IP;LocalPort=$Port;OwningProcess=$Owner}
}

Scenario 'Keep valid neighbors when a TCP row lacks required properties' {
    function Get-NetTCPConnection { Row; [pscustomobject]@{LocalPort=1}; Row '::1' 8888 }
    $r = @(Get-LocalTcpListeners)
    Equal @($r.LocalPort) @(7777,8888)
}
