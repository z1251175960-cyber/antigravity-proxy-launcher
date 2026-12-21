# Validate response field boundaries without logging proxy headers

function Read-Field([string]$Line) {
    $wire = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 200 OK`r`n$Line`r`n`r`n")
    $s = [IO.MemoryStream]::new($wire)
    try { Read-ProxyHttpResponse -Stream $s } finally { $s.Dispose() }
}

Scenario 'Reject whitespace before a field name separator' {
    Equal (Test-ProxyHttpField 'Proxy-Agent : value') $false
    Reject { Read-Field 'Proxy-Agent : value' } 'Invalid HTTP header'
}

Scenario 'Require a field name rather than an empty prefix' {
    Equal (Test-ProxyHttpField ': private-fixture') $false
    Reject { Read-Field ': private-fixture' } 'Invalid HTTP header'
}

Scenario 'Accept empty field values in a complete head' {
    Equal (Test-ProxyHttpField 'X-Empty:') $true
    Equal (Read-Field 'X-Empty:').HeaderCount 1
}

Scenario 'Handle horizontal tabs and colons inside a field value' {
    Equal (Test-ProxyHttpField "Link:`t<https://example.test:443/>") $true
    Equal (Read-Field "Link:`t<https://example.test:443/>").HeaderCount 1
}

Scenario 'Permit token punctuation without treating it as pattern syntax' {
    Equal (Test-ProxyHttpField 'X!#$%&''*+-.^_`|~: x') $true
    Equal (Read-Field 'X!#$%&''*+-.^_`|~: x').HeaderCount 1
}

Scenario 'Reject obsolete folded header continuations' {
    Equal (Test-ProxyHttpField "`tcontinued: value") $false
    Reject { Read-Field "`tcontinued: value" } 'Invalid HTTP header'
}

Scenario 'Do not accept a control byte embedded in a header value' {
    Equal (Test-ProxyHttpField ('X-Note: private-fixture'+[char]0+'end')) $false
    Reject { Read-Field ('X-Note: private-fixture'+[char]0+'end') } 'Invalid HTTP header'
}

Scenario 'Prevent a second status line from masquerading as a response field' {
    Equal (Test-ProxyHttpField 'HTTP/1.1 407 Denied') $false
    Reject { Read-Field 'HTTP/1.1 407 Denied' } 'Invalid HTTP header'
}

Scenario 'Bound work on a response carrying many tiny fields' {
    Equal (Read-Field (("X:a`r`n"*127)+'Y:b')).HeaderCount 128
    Reject { Read-Field (("X:a`r`n"*128)+'X:private-fixture') } 'Too many HTTP'
}

Scenario 'Classify invalid fields separately from a truncated reply on a live fixture' {
    $wire = [Text.Encoding]::ASCII.GetBytes("HTTP/1.0 200 OK`r`nprivate-fixture`r`n`r`n")
    $f = Start-LoopbackFixture -Reply $wire
    try {
        $r = Test-ProxyProtocol -Candidate $f.Candidate
        Equal $r.Ok $false
        Equal $r.Code 'http_headers_invalid'
        Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
    } finally { Stop-LoopbackFixture $f }
}
