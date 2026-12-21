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
