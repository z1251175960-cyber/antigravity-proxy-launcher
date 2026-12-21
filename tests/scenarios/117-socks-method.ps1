# Explain SOCKS5 greeting results without attempting authentication

function Probe-Method([byte[]]$Reply,[string]$Expected,[string]$Code,[string]$Scheme='socks5',[int]$Delay=0) {
    $f = Start-LoopbackFixture -Scheme $Scheme -Reply $Reply -FragmentDelayMs $Delay
    try {
        $r = Test-ProxyProtocol -Candidate $f.Candidate
        Equal $r.SocksMethodResult $Expected
        Equal $r.Code $Code
        Equal $r.TransportScheme $Scheme
        Equal $r.Ok ([bool]($Code -eq 'ok'))
        Equal $r.StatusCode $null
        Equal $f.Requests.ToArray() @('05-01-00')
    } finally { Stop-LoopbackFixture $f }
}

Scenario 'Separate no acceptable method from a generic SOCKS refusal' {
    Probe-Method @(5, 255) 'no_acceptable_method' 'socks5_handshake_rejected'
}

Scenario 'Check the reply version before interpreting a method byte' {
    Probe-Method @(4, 2) 'wrong_version' 'socks5_handshake_rejected'
}

Scenario 'Distinguish an unoffered GSSAPI method from a password requirement' {
    Probe-Method @(5, 1) 'gssapi_not_offered' 'socks5_handshake_rejected'
}

Scenario 'Keep the existing authentication-required code without attempting login' {
    Probe-Method @(5, 2) 'auth_required' 'socks5_auth_required'
}

Scenario 'Classify a private unoffered method without echoing response data' {
    Probe-Method @(5, 128) 'method_not_offered' 'socks5_handshake_rejected'
}

Scenario 'Mark a short greeting incomplete instead of treating it as an authentication response' {
    Probe-Method @(5) 'incomplete' 'socks5_handshake_rejected'
}

Scenario 'Accept the offered no-auth method and stop before a SOCKS destination request' {
    Probe-Method @(5, 0) 'no_auth' 'ok'
}

Scenario 'Retain remote-DNS transport identity when checking a fragmented greeting' {
    Probe-Method @(5,0) 'no_auth' 'ok' -Scheme socks5h -Delay 3
}

Scenario 'Require a complete two-byte pair when interpreting a method selection' {
    Equal (Get-Socks5MethodResult $null) 'incomplete'
    Equal (Get-Socks5MethodResult @()) 'incomplete'
    Equal (Get-Socks5MethodResult @(5,0,0)) 'incomplete'
    Equal (Get-Socks5MethodResult @(0,0)) 'wrong_version'
}

Scenario 'Cover the entire SOCKS method range without network or credentials' {
    $totals = @{}
    foreach ($n in 0..255) {
        $key = Get-Socks5MethodResult @(5,$n)
        if (-not $totals.ContainsKey($key)) { $totals[$key] = 0 }
        $totals[$key]++
    }
    Equal $totals.Count 5
    Equal $totals['no_auth'] 1
    Equal $totals['no_acceptable_method'] 1
    Equal $totals['method_not_offered'] 252
}
