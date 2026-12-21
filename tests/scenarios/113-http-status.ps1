# Fix HTTP CONNECT response classification and status-line parsing

function Connect-Status([int]$Number) {
    $reply = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 $Number private-fixture`r`n`r`n")
    $server = Start-LoopbackFixture -Reply $reply
    try {
        $r = Test-ProxyProtocol -Candidate $server.Candidate -ConnectTarget 'example.test:443'
        Equal $server.Requests.Count 1
        Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
        $r
    } finally { Stop-LoopbackFixture $server }
}

Scenario 'Reject NUL and DEL in otherwise successful reason phrases' {
    Equal (ConvertFrom-ProxyStatusLine "HTTP/1.1 200 private-fixture`0") $null
    Equal (ConvertFrom-ProxyStatusLine ('HTTP/1.1 200 '+[char]127)) $null
}

Scenario 'Read a numeric status from a legacy proxy with no phrase' {
    Equal (ConvertFrom-ProxyStatusLine 'HTTP/1.0 200') 200
    Equal (ConvertFrom-ProxyStatusLine 'HTTP/1.1 200 ') 200
}

Scenario 'Allow compatibility tabs without accepting status text as a number' {
    Equal (ConvertFrom-ProxyStatusLine "HTTP/1.0`t407`tRequired") 407
    Equal (ConvertFrom-ProxyStatusLine 'HTTP/1.1   407 auth') 407
}

Scenario 'Exclude non-HTTP protocols and unsupported major versions' {
    Equal (ConvertFrom-ProxyStatusLine 'ICY 200 OK') $null
    Equal (ConvertFrom-ProxyStatusLine 'HTTP/2 200 OK') $null
    Equal (ConvertFrom-ProxyStatusLine 'HTTP/1.2 200 OK') $null
    Equal (ConvertFrom-ProxyStatusLine 'http/1.1 200 OK') $null
}

Scenario 'Require exactly three ASCII status digits' {
    Equal (ConvertFrom-ProxyStatusLine 'HTTP/1.1 0200') $null
    Equal (ConvertFrom-ProxyStatusLine 'HTTP/1.1 20') $null
    Equal (ConvertFrom-ProxyStatusLine 'HTTP/1.1 2e2') $null
    Equal (ConvertFrom-ProxyStatusLine ('HTTP/1.1 20'+[char]0xff10)) $null
}

Scenario 'Reject invalid status classes and attached punctuation' {
    Equal (ConvertFrom-ProxyStatusLine 'HTTP/1.1 000') $null
    Equal (ConvertFrom-ProxyStatusLine 'HTTP/1.1 600 OK') $null
    Equal (ConvertFrom-ProxyStatusLine 'HTTP/1.0 200.OK') $null
}

Scenario 'Do not search for a success line inside another response' {
    Equal (ConvertFrom-ProxyStatusLine "HTTP/1.1 407 no`r`nHTTP/1.1 200 OK") $null
    Equal (ConvertFrom-ProxyStatusLine 'X: HTTP/1.1 200 OK') $null
}

Scenario 'Treat successful non-200 CONNECT replies as tunnel acknowledgements' {
    $r = Connect-Status 204
    Equal $r.Ok $true
    Equal $r.StatusCode 204
    Equal $r.Detail 'HTTP CONNECT succeeded (204).'
}

Scenario 'Exercise the upper boundary of the CONNECT success class on loopback' {
    $r = Connect-Status 299
    Equal $r.Code 'ok'
    Equal $r.StatusCode 299
}

Scenario 'Never follow redirects or report a 3xx tunnel as connected' {
    $r = Connect-Status 300
    Equal $r.Ok $false
    Equal $r.StatusCode 300
    Equal $r.Code 'http_connect_rejected'
}
