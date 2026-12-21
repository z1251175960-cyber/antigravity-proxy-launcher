# Make transport failures and the limits of successful probes explicit

function Probe-Phase([string]$Scheme,[hashtable]$Options,[string]$Phase,[string]$Scope,[string]$Code) {
    $f = Start-LoopbackFixture -Scheme $Scheme @Options
    try {
        $r = Test-ProxyProtocol -Candidate $f.Candidate -TimeoutMilliseconds 3000
        Equal $r.Code $Code
        Equal $r.ProbePhase $Phase
        Equal $r.ProbeScope $Scope
        Check ($r.ProbeElapsedMilliseconds -ge 0 -and $r.ProbeElapsedMilliseconds -lt 4500)
        Equal $r.ProbeTimeoutMilliseconds 3000
        Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
    } finally { Stop-LoopbackFixture $f }
}

Scenario 'Expose HTTP success as a CONNECT acknowledgement, not end-to-end app health' {
    Probe-Phase 'http' @{} 'http' 'http_connect' 'ok'
}

Scenario 'Keep SOCKS method selection distinct from a destination tunnel' {
    Probe-Phase 'socks5' @{} 'socks5' 'socks5_greeting' 'ok'
}

Scenario 'Mark a failed HTTPS proxy negotiation as TLS, not a destination refusal' {
    Probe-Phase 'https' @{} 'tls' 'proxy_tls' 'tls_handshake_failed'
}

Scenario 'Identify a rejected SOCKS selection as a completed greeting exchange' {
    Probe-Phase 'socks5h' @{Reply=[byte[]]@(5, 255)} 'socks5' 'socks5_greeting' 'socks5_handshake_rejected'
}

Scenario 'Keep status-based refusals at the HTTP phase with no raw response fields' {
    Probe-Phase 'http' @{Reply=[Text.Encoding]::ASCII.GetBytes("HTTP/1.1 403 private-fixture`r`n`r`n")} 'http' 'http_connect' 'http_connect_rejected'
}

Scenario 'Mark a missing reply as an attempted exchange without claiming a status code' {
    Probe-Phase 'http' @{Reply=[byte[]]@()} 'http' 'http_connect' 'http_response_missing'
}

Scenario 'Separate a refused TCP socket from protocol negotiation failures' {
    $bound = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback,0)
    try {
        $bound.Start()
        $port = $bound.LocalEndpoint.Port
        $bound.Stop()
        $r = Test-ProxyProtocol (New-ProxyCandidate "127.0.0.1:$port" test) -TimeoutMilliseconds 4500
        Equal $r.ProbePhase 'connect'
        Equal $r.ProbeScope 'tcp_connect'
        Equal $r.Ok $false
    } finally { $bound.Stop() }
}

Scenario 'Use one monotonic elapsed time when response delivery exceeds the probe timeout' {
    $f = Start-LoopbackFixture -Scheme socks5 -ResponseDelayMs 600
    try {
        $r = Test-ProxyProtocol $f.Candidate -TimeoutMilliseconds 200
        Equal $r.Code 'probe_timeout'
        Equal $r.ProbePhase 'socks5'
        Check ($r.ProbeElapsedMilliseconds -ge 120 -and $r.ProbeElapsedMilliseconds -lt 1200)
    } finally { Stop-LoopbackFixture $f }
}

Scenario 'Preserve only counts for a successful header section containing private metadata' {
    $wire = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 200 OK`r`nX-App: private-fixture`r`n`r`n")
    $f = Start-LoopbackFixture -Reply $wire
    try {
        $r = Test-ProxyProtocol $f.Candidate
        Equal $r.HttpHeaderCount 1
        Equal $r.HttpHeadBytes $wire.Length
        Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
    } finally { Stop-LoopbackFixture $f }
}

Scenario 'Do not supply HTTP measurements for a successful SOCKS exchange' {
    $f = Start-LoopbackFixture -Scheme socks5h
    try {
        $r = Test-ProxyProtocol $f.Candidate
        Equal $r.HttpHeaderCount $null
        Equal $r.HttpHeadBytes $null
        Equal $r.ProbeScope 'socks5_greeting'
        Equal $r.SocksMethodResult 'no_auth'
    } finally { Stop-LoopbackFixture $f }
}
