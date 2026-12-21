# Fix ambiguous diagnostic endpoint authorities before URI normalization

Scenario 'Require an explicit port to contain digits rather than accepting an empty colon' {
    Reject { ConvertTo-DiagnosticEndpoint 'https://private-fixture.test:/' } 'HTTPS'
    Reject { ConvertTo-DiagnosticEndpoint 'https://[::1]:/' } 'HTTPS'
}

Scenario 'Disallow shortened numeric authorities before URI normalization' {
    Reject { ConvertTo-DiagnosticEndpoint 'https://127.1/' } 'HTTPS'
    Reject { ConvertTo-DiagnosticEndpoint 'https://127.00.0.1/path' } 'HTTPS'
}

Scenario 'Reject an IPv6 zone suffix that would be lost in the diagnostic authority' {
    Reject { ConvertTo-DiagnosticEndpoint 'https://[::1%25private-fixture]/' } 'HTTPS'
    Reject { ConvertTo-DiagnosticEndpoint 'https://[::1%3]:9000/' } 'HTTPS'
}

Scenario 'Do not turn an encoded or ambiguous hostname into a curl destination' {
    Reject { ConvertTo-DiagnosticEndpoint 'https://private-fixture%2Etest/' } 'HTTPS'
    Reject { ConvertTo-DiagnosticEndpoint 'https://-private-fixture.test/' } 'HTTPS'
    Reject { ConvertTo-DiagnosticEndpoint 'https://private-fixture..test/' } 'HTTPS'
}

Scenario 'Reject empty and non-empty user information in the raw authority' {
    Reject { ConvertTo-DiagnosticEndpoint 'https://@localhost/' } 'HTTPS'
    Reject { ConvertTo-DiagnosticEndpoint 'https://private-fixture@localhost:8080/' } 'HTTPS'
}

Scenario 'Apply a finite length before preparing the curl stdin payload' {
    $s = 'https://localhost/'
    $v = $s+('a'*(8192-$s.Length))
    Equal (ConvertTo-DiagnosticEndpoint $v).Host 'localhost'
    Reject { ConvertTo-DiagnosticEndpoint ($v+'x') } 'HTTPS'
}

Scenario 'Disallow line and paragraph separators inside a request URL' {
    foreach ($c in 0x85,0x2028,0x2029) {
        Reject { ConvertTo-DiagnosticEndpoint ('https://localhost/private-fixture'+[char]$c) } 'HTTPS'
    }
}

Scenario 'Keep user-like text outside the authority as ordinary URL components' {
    $r = ConvertTo-DiagnosticEndpoint 'https://example.test/a@b?to=x@y#fragment'
    Equal $r.Host 'example.test'
    Equal $r.UserInfo ''
    Equal $r.Query '?to=x@y'
}

Scenario 'Preserve ports and brackets on valid IPv6 diagnostic endpoints' {
    $r = ConvertTo-DiagnosticEndpoint 'https://[::1]:9443/path'
    Equal $r.Port 9443
    $a = Get-DiagnosticAuthority $r
    Equal $a.hostName '::1'
    Equal $a.url 'https://[::1]:9443'
    Equal (Get-DiagnosticAuthority ([uri]'https://example.test:443/')).url 'https://example.test'
}

Scenario 'Accept case-insensitive HTTPS with percent-encoded path data' {
    $r = ConvertTo-DiagnosticEndpoint 'HTTPS://EXAMPLE.TEST/%E6%B5%8B%E8%AF%95?q=a%20b'
    Equal $r.Port 443
    Equal $r.Host 'example.test'
    Equal $r.AbsolutePath '/%E6%B5%8B%E8%AF%95'
}
