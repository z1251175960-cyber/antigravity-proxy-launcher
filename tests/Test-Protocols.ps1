[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'scripts\ProxyLauncher.Common.ps1')
. (Join-Path $PSScriptRoot 'TestSupport.ps1')
. (Join-Path $PSScriptRoot 'LoopbackFixture.ps1')

function Test-Exchange {
    param([hashtable]$Server, [string]$ExpectedCode, [int]$Timeout = 1500, [int]$HttpStatus = 0)
    $fixture = Start-LoopbackFixture @Server
    try {
        $watch = [Diagnostics.Stopwatch]::StartNew()
        $result = Test-ProxyProtocol -Candidate $fixture.Candidate -ConnectTarget 'EXAMPLE.test:8443' -TimeoutMilliseconds $Timeout
        $watch.Stop()
        $scheme = $fixture.Candidate.Uri.Scheme
        Assert ($result.Code -ceq $ExpectedCode) "$scheme expected $ExpectedCode, got $($result.Code): $($result.Detail)"
        Assert ($result.Ok -eq ($ExpectedCode -eq 'ok') -and $result.TransportScheme -eq $scheme) "$scheme result and transport"
        Assert ($fixture.Requests.Count -eq 1) "$scheme should perform one exchange"
        $sent = $fixture.Requests.ToArray()[0]
        if ($scheme -eq 'http') {
            Assert ($sent.StartsWith("CONNECT example.test:8443 HTTP/1.1`r`nHost: example.test:8443`r`n")) 'CONNECT target and Host header'
        } elseif ($scheme -like 'socks*') {
            Assert ($sent -ceq '05-01-00') 'only the no-auth greeting is sent'
        } else {
            Assert ($sent.StartsWith('16-03-')) 'TLS ClientHello must precede CONNECT'
        }
        if ($HttpStatus) { Assert ($result.StatusCode -eq $HttpStatus) "$scheme numeric status" }
        Assert ($result.Detail -notmatch 'private-marker') 'server reason phrases must not enter logs'
        if ($ExpectedCode -eq 'probe_timeout') {
            Assert ($watch.ElapsedMilliseconds -lt ($Timeout + 650)) "$scheme handshake exceeded the shared deadline"
        }
    } finally { Stop-LoopbackFixture $fixture }
}

function HttpReply([string]$Line) { return ,([Text.Encoding]::ASCII.GetBytes($Line + "`r`n`r`n")) }

Test-Exchange @{ Scheme = 'http' } 'ok' -HttpStatus 200
Test-Exchange @{ Scheme = 'socks5' } 'ok'
Test-Exchange @{ Scheme = 'socks5h'; FragmentDelayMs = 10 } 'ok'
Test-Exchange @{ Scheme = 'http'; FragmentDelayMs = 3 } 'ok' -HttpStatus 200
Test-Exchange @{ Scheme = 'https' } 'tls_handshake_failed'
Test-Exchange @{ Scheme = 'http'; Reply = (HttpReply 'HTTP/1.1 407 Proxy Authentication Required') } 'http_auth_required' -HttpStatus 407
Test-Exchange @{ Scheme = 'socks5'; Reply = [byte[]](5,2) } 'socks5_auth_required'
Test-Exchange @{ Scheme = 'http'; Reply = (HttpReply 'HTTP/1.0 200 private-marker') } 'ok' -HttpStatus 200
Test-Exchange @{ Scheme = 'http'; Reply = (HttpReply 'HTTP/1.1 403 private-marker') } 'http_connect_rejected' -HttpStatus 403
Test-Exchange @{ Scheme = 'http'; Reply = (HttpReply 'HTTP/1.1 200.not-a-status') } 'http_connect_rejected'
Test-Exchange @{ Scheme = 'http'; Reply = (HttpReply 'NOT HTTP') } 'http_connect_rejected'
Test-Exchange @{ Scheme = 'http'; Reply = [Text.Encoding]::ASCII.GetBytes('HTTP/1.1 200') } 'http_response_incomplete'
Test-Exchange @{ Scheme = 'http'; Reply = [byte[]]@() } 'http_response_missing'
Test-Exchange @{ Scheme = 'http'; Reply = (HttpReply ('HTTP/1.1 200 ' + ('x' * 4100))) } 'http_response_incomplete'
Test-Exchange @{ Scheme = 'socks5'; Reply = [byte[]](5,255) } 'socks5_handshake_rejected'
Test-Exchange @{ Scheme = 'socks5'; Reply = [byte[]](5) } 'socks5_handshake_rejected'
Test-Exchange @{ Scheme = 'socks5'; Reply = [byte[]](4,0) } 'socks5_handshake_rejected'
Test-Exchange @{ Scheme = 'http'; FragmentDelayMs = 40 } 'probe_timeout' -Timeout 250
Test-Exchange @{ Scheme = 'https'; ResponseDelayMs = 700 } 'probe_timeout' -Timeout 250
Test-Exchange @{ Scheme = 'socks5'; ResponseDelayMs = 700 } 'probe_timeout' -Timeout 250
function Test-IPv6Loopback {
    # Some Windows filtering policies allow bind(::1) but deny connect(::1).
    # Only skip for a failure in this independent raw socket control.
    if (-not [Net.Sockets.Socket]::OSSupportsIPv6) {
        Write-Warning 'IPv6 loopback unavailable: OS does not support IPv6.'
        return $false
    }
    $ip = [Net.IPAddress]::IPv6Loopback
    $listener = [Net.Sockets.TcpListener]::new($ip, 0)
    $client = [Net.Sockets.TcpClient]::new($ip.AddressFamily)
    try {
        $listener.Start()
        $client.Connect($ip, $listener.LocalEndpoint.Port)
        return $true
    } catch {
        $cause = $_.Exception.GetBaseException()
        if ($cause -isnot [Net.Sockets.SocketException] -or
            $cause.SocketErrorCode -notin @('AccessDenied','AddressNotAvailable','AddressFamilyNotSupported','NetworkUnreachable')) { throw }
        Write-Warning "IPv6 live fixtures skipped: raw ::1 socket control failed ($($cause.SocketErrorCode), $($cause.ErrorCode))."
        return $false
    } finally { $client.Dispose(); $listener.Stop() }
}
if (Test-IPv6Loopback) {
    Test-Exchange @{ Scheme = 'http'; Address = [Net.IPAddress]::IPv6Loopback } 'ok' -HttpStatus 200
    Test-Exchange @{ Scheme = 'socks5'; Address = [Net.IPAddress]::IPv6Loopback } 'ok'
    Write-Host 'IPv6 live loopback: HTTP and SOCKS5 passed.'
}
# Keep the TCP port reserved but not listening; no unrelated process is probed.
$socket = [Net.Sockets.Socket]::new([Net.Sockets.AddressFamily]::InterNetwork, [Net.Sockets.SocketType]::Stream, [Net.Sockets.ProtocolType]::Tcp)
try {
    $socket.Bind([Net.IPEndPoint]::new([Net.IPAddress]::Loopback, 0))
    $port = $socket.LocalEndPoint.Port
    $candidate = New-ProxyCandidate -Value "127.0.0.1:$port" -Source 'test'
    $refused = Test-ProxyProtocol -Candidate $candidate -TimeoutMilliseconds 3500
    Assert (-not $refused.Ok -and $refused.Code -eq 'tcp_connect_failed') 'classify a refused connection independently of OS language'
} finally { $socket.Dispose() }
Assert ((Get-LauncherErrorCode 'http_auth_required') -eq 'proxy_auth_required') 'HTTP 407 stable error code'
Assert ((Get-LauncherErrorCode 'socks5_auth_required') -eq 'proxy_auth_required') 'SOCKS5 stable error code'
Write-Host 'HTTP, SOCKS5, TLS, deadline and loopback address checks passed.'
