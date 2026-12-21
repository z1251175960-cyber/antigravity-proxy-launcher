# Process provisional HTTP responses before a final CONNECT reply

$early = "HTTP/1.1 103 Early Hints`r`nLink: private-fixture`r`n`r`n"
$ok = "HTTP/1.1 200 OK`r`n`r`n"
$auth = "HTTP/1.1 407 denied`r`n`r`n"
function Parse-Heads([string]$Wire,[int]$Max=32768) {
    $s = [IO.MemoryStream]::new([Text.Encoding]::ASCII.GetBytes($Wire))
    try { Read-ProxyHttpResponse -Stream $s -MaxBytes $Max } finally { $s.Dispose() }
}

Scenario 'Read a coalesced interim and final reply without losing buffered bytes' {
    $r = Parse-Heads ($early+$ok)
    Equal $r.StatusCode 200
    Equal $r.InformationalCount 1
    Equal $r.HeadBytes ($early.Length+$ok.Length)
}

Scenario 'Reset field counters between interim and final responses' {
    $r = Parse-Heads ($early+$early+$auth)
    Equal $r.StatusCode 407
    Equal $r.HeaderCount 0
    Equal $r.InformationalCount 2
}

Scenario 'Allow different informational codes without assuming a successful final result' {
    $r = Parse-Heads ("HTTP/1.1 100 Continue`r`n`r`nHTTP/1.1 102 Processing`r`n`r`n"+$auth)
    Equal $r.StatusCode 407
    Equal $r.InformationalCount 2
}

Scenario 'Never treat a switching-protocols reply as an interim tunnel success' {
    $r = Parse-Heads ("HTTP/1.1 101 Switching Protocols`r`n`r`n"+$ok)
    Equal $r.StatusCode 101
    Equal $r.InformationalCount 0
}

Scenario 'Reject an informational-only stream before it can be mistaken for a final response' {
    Reject { Parse-Heads $early } 'Incomplete'
    Reject { Parse-Heads ($early+'HTTP/1.') } 'Incomplete'
}

Scenario 'Apply the header limit to all interim and final bytes together' {
    $wire = $early+$ok
    Equal (Parse-Heads $wire $wire.Length).StatusCode 200
    Reject { Parse-Heads $wire ($wire.Length-1) } 'oversized'
}

Scenario 'Enforce a bounded interim response count independently of header sizes' {
    Equal (Parse-Heads (($early*8)+$ok)).InformationalCount 8
    Reject { Parse-Heads (($early*9)+$ok) } 'informational'
}

Scenario 'Require each interim status line to stand on its own before accepting a final reply' {
    $r = Parse-Heads ($early+"HTTP/1.1 1xx invalid`r`n`r`n"+$ok)
    Equal $r.StatusCode $null
    Equal $r.InformationalCount 1
}

Scenario 'Carry a partially read final status across a multi-kilobyte interim response' {
    $long = $early.Replace('private-fixture',('a'*(4092-$early.Length+15)))
    Equal $long.Length 4092
    $r = Parse-Heads ($long+$ok)
    Equal $r.StatusCode 200
    Equal $r.InformationalCount 1
}

Scenario 'Return the final authentication verdict from a real multi-response proxy exchange' {
    $f = Start-LoopbackFixture -Reply ([Text.Encoding]::ASCII.GetBytes($early+$auth))
    try {
        $r = Test-ProxyProtocol -Candidate $f.Candidate
        Equal $r.Code 'http_auth_required'
        Equal $r.InformationalCount 1
        Equal $f.Requests.Count 1
        Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
    } finally { Stop-LoopbackFixture $f }
}
