# Carry transport scope and timing through status, reports and validation output

$statusTool = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
function Check-Status([string]$Scheme,[hashtable]$Options) {
    $f = Start-LoopbackFixture -Scheme $Scheme @Options
    try {
        $raw = & $statusTool -NoConfig -SkipAppCheck -AllowRemoteProxy -Proxy $f.Candidate.Uri.AbsoluteUri -AsJson -ProxyTimeoutMilliseconds 3000
        Check ("$raw" -notmatch 'private-fixture')
        Equal $f.Requests.Count 1
        $raw | ConvertFrom-Json
    } finally { Stop-LoopbackFixture $f }
}

Scenario 'Show greeting scope in runtime status instead of implying destination reachability' {
    $r = Check-Status 'socks5' @{}
    Equal $r.proxyProbe.scope 'socks5_greeting'
    Equal $r.proxyProbe.phase 'socks5'
    Equal $r.proxyProtocolCode 'ok'
    Equal $r.proxyProbe.socksMethod 'no_auth'
}

Scenario 'Report the SOCKS method decision on a rejected protocol-only endpoint' {
    $r = Check-Status 'socks5h' @{Reply=[byte[]]@(5, 2)}
    Equal $r.proxyProbe.scope 'socks5_greeting'
    Equal $r.proxyProbe.phase 'socks5'
    Equal $r.proxyProtocolCode 'socks5_auth_required'
    Equal $r.proxyProbe.socksMethod 'auth_required'
}

Scenario 'Keep a failed HTTPS negotiation distinguishable from a rejected CONNECT request' {
    $r = Check-Status 'https' @{}
    Equal $r.proxyProbe.scope 'proxy_tls'
    Equal $r.proxyProbe.phase 'tls'
    Equal $r.proxyProtocolCode 'tls_handshake_failed'
    Equal $r.proxyUrl $null
}

Scenario 'Surface an HTTP refusal without reporting a selected proxy' {
    $r = Check-Status 'http' @{Reply=[Text.Encoding]::ASCII.GetBytes("HTTP/1.1 403 private-fixture`r`n`r`n")}
    Equal $r.proxyProbe.scope 'http_connect'
    Equal $r.proxyProbe.phase 'http'
    Equal $r.proxyProtocolCode 'http_connect_rejected'
    Equal $r.proxyUrl $null
}

Scenario 'Propagate a received informational count and final header size into JSON status' {
    $wire = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 100 OK`r`n`r`nHTTP/1.1 200 OK`r`nX: private-fixture`r`n`r`n")
    $r = Check-Status http @{Reply=$wire}
    Equal $r.proxyProbe.interimResponses 1
    Equal $r.proxyProbe.httpHeaderCount 1
    Equal $r.proxyProbe.httpHeadBytes $wire.Length
    Equal $r.proxyProbe.timeoutMilliseconds 3000
}

Scenario 'Keep probe evidence absent when validation stops before TCP' {
    $r = & $statusTool -NoConfig -SkipAppCheck -Proxy 'invalid' -AsJson | ConvertFrom-Json
    Equal $r.proxyProbe $null
    Equal $r.proxyErrorCode 'proxy_url_invalid'
    Equal (Get-ProxyProbeSummary $null) $null
}

Scenario 'Show a null probe summary for listeners without a verified owner' {
    function Get-LocalTcpListeners { @() }
    $v = Get-ProxyListenerValidation (New-ProxyCandidate 'localhost:8000' test)
    Equal $v.Reason 'no_listener'
    Equal $v.ProbeSummary $null
    Equal (Get-ProxyProbeSummary $v) $null
}

Scenario 'Include per-attempt measurement data without a second handshake' {
    $f = Start-LoopbackFixture
    try {
        function Get-LocalTcpListeners { [pscustomobject]@{LocalAddress='127.0.0.1';LocalPort=$f.Candidate.Port;OwningProcess=81} }
        function Get-Process { [pscustomobject]@{Id=81;ProcessName='mihomo';Path='C:\Test\mihomo.exe'} }
        $d = Get-ProxyDiscoveryReport -Candidates @($f.Candidate)
        Equal $d.attempts[0].probe.scope 'http_connect'
        Equal $d.attempts[0].validation.ProbeSummary.phase 'http'
        Equal $f.Requests.Count 1
    } finally { Stop-LoopbackFixture $f }
}

Scenario 'Keep internal error messages outside the allowlisted observation summary' {
    $p = [pscustomobject]@{ProbeScope='tcp_connect'; ProbePhase='connect'; ProbeTimeoutMilliseconds=500; ProbeElapsedMilliseconds=3; SocksMethodResult=$null; InformationalCount=0; HttpHeaderCount=$null; HttpHeadBytes=$null; Detail='private-fixture'}
    $r = Get-ProxyProbeSummary $p
    Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
    Equal $r.elapsedMilliseconds 3
    Equal (Get-ProxyProbeSummary ([pscustomobject]@{Ok=$true})) $null
}

Scenario 'Deliver a consistent summary on validate-only launcher output' {
    $f = Start-LoopbackFixture -Scheme socks5
    try {
        $cmd = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
        $r = & $cmd -NoConfig -AllowRemoteProxy -ValidateOnly -Proxy $f.Candidate.Uri.AbsoluteUri -AsJson | ConvertFrom-Json
        Equal $r.proxyProbe.scope 'socks5_greeting'
        Equal $r.proxyProbe.socksMethod 'no_auth'
        Equal $r.proxyProbe.elapsedMilliseconds $r.proxyValidation.ProbeElapsedMilliseconds
    } finally { Stop-LoopbackFixture $f }
}
