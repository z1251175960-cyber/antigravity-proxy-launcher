# Explain HTTP CONNECT outcomes without exposing gateway messages

function Check-ConnectPolicy([int]$Number,[string]$Expected) {
    $wire = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 $Number private-fixture`r`nX-Info: private-fixture`r`n`r`n")
    $f = Start-LoopbackFixture -Reply $wire
    try {
        $r = Test-ProxyProtocol $f.Candidate
        Equal $r.StatusCode $Number
        Equal $r.HttpDisposition $Expected
        Equal (Get-ProxyProbeSummary $r).httpDisposition $Expected
        Equal $r.Ok ([bool]($Number -ge 200 -and $Number -lt 300))
        Equal $f.Requests.Count 1
        Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
    } finally { Stop-LoopbackFixture $f }
}

Scenario 'Expose a disposition for successful responses and proxy authentication refusals' {
    Check-ConnectPolicy 200 'tunnel_acknowledged'
    Check-ConnectPolicy 407 'authentication_required'
    Equal (Get-ConnectDisposition $null) $null
}

Scenario 'Keep protocol upgrades distinct from a tunnel acknowledgement' {
    Check-ConnectPolicy 101 'unexpected_upgrade'
}

Scenario 'Recognize redirect responses without making a second request' {
    Check-ConnectPolicy 302 'redirect_not_followed'
    Equal (Get-ConnectDisposition 399) 'redirect_not_followed'
    Equal (Get-ConnectDisposition 400) 'rejected'
}

Scenario 'Differentiate a policy refusal from missing proxy authentication' {
    Check-ConnectPolicy 403 'forbidden'
}

Scenario 'Identify method rejection or missing gateway support' {
    Check-ConnectPolicy 405 'connect_not_supported'
    Check-ConnectPolicy 501 'connect_not_supported'
}

Scenario 'Separate destination or gateway timeout responses from a local stopwatch timeout' {
    Check-ConnectPolicy 408 'response_timeout'
    Check-ConnectPolicy 504 'response_timeout'
}

Scenario 'Recognize rate limiting without adding hidden retries' {
    Check-ConnectPolicy 429 'rate_limited'
}

Scenario 'Report a bad gateway separately from a TCP socket failure' {
    Check-ConnectPolicy 502 'bad_gateway'
}

Scenario 'Surface temporary service unavailability without assuming a retry time' {
    Check-ConnectPolicy 503 'unavailable'
}

Scenario 'Preserve unknown rejection statuses and avoid HTTP labels on SOCKS observations' {
    Check-ConnectPolicy 599 'rejected'
    $f = Start-LoopbackFixture -Scheme socks5
    try {
        $r = Test-ProxyProtocol $f.Candidate
        Equal $r.HttpDisposition $null
        Equal (Get-ProxyProbeSummary $r).httpDisposition $null
    } finally { Stop-LoopbackFixture $f }
}
