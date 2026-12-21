# Fix truncated CONNECT replies being accepted after only a status line

function Head([string]$Text,[int]$Limit=32768,[int]$StatusLimit=4096) {
    $s = [IO.MemoryStream]::new([Text.Encoding]::ASCII.GetBytes($Text))
    try { Read-ProxyHttpResponse -Stream $s -MaxBytes $Limit -MaxStatusBytes $StatusLimit }
    finally { $s.Dispose() }
}
$line = "HTTP/1.1 200 OK`r`n"
$blank = "`r`n"

Scenario 'Treat EOF after a success line as incomplete rather than a tunnel' {
    Reject { Head $line } 'Incomplete'
    $f = Start-LoopbackFixture -Reply ([Text.Encoding]::ASCII.GetBytes($line))
    try {
        $r = Test-ProxyProtocol -Candidate $f.Candidate
        Equal $r.Code 'http_response_incomplete'
        Equal $r.Ok $false
    } finally { Stop-LoopbackFixture $f }
}

Scenario 'Distinguish an empty transport reply from partial header bytes' {
    Equal (Head '') $null
    Reject { Head 'HTTP/' } 'Incomplete'
    Reject { Head ($line+'X: private-fixture') } 'Incomplete'
}

Scenario 'Count complete fields without retaining response values' {
    $r = Head ($line+"X-Note: private-fixture`r`nX-Test: 1`r`n`r`n")
    Equal $r.HeaderCount 2
    Equal $r.StatusCode 200
    Check (($r | ConvertTo-Json) -notmatch 'private-fixture|X-Note')
}

Scenario 'Do not interpret data following a successful tunnel boundary as headers' {
    $r = Head ($line+$blank+"HTTP/1.1 407 No`r`n`r`n")
    Equal $r.StatusCode 200
    Equal $r.HeaderCount 0
    Equal $r.HeadBytes ($line.Length+2)
}

Scenario 'Accept a complete head using the exact permitted number of bytes' {
    $headText = $line+$blank
    Equal (Head $headText $headText.Length).HeadBytes $headText.Length
    Reject { Head $headText ($headText.Length-1) } 'oversized'
}

Scenario 'Count both line terminator bytes against the status cap' {
    Equal (Head ($line+$blank) 256 $line.Length).StatusCode 200
    Reject { Head ($line+$blank) 256 ($line.Length-1) } 'oversized'
}

Scenario 'Reject bare line feeds in either the status or field section' {
    Reject { Head "HTTP/1.1 200 OK`n`n" } 'Incomplete'
    Reject { Head ($line+"X: private-fixture`n`r`n") } 'Incomplete'
}

Scenario 'Find a field terminator when CR and LF straddle a read boundary' {
    $v = 'X: ' + ('a' * (4095-$line.Length-3))
    $r = Head ($line+$v+$blank+$blank)
    Equal $r.HeadBytes 4099
    Equal $r.HeaderCount 1
}

Scenario 'Reject a head which reaches the aggregate cap without a blank line' {
    Reject { Head ($line+'Long: '+('x'*32768)+$blank+$blank) } 'oversized'
    Equal (Head ($line+$blank+('x'*34000))).StatusCode 200
}

Scenario 'Complete a fragmented header exchange with one real loopback request' {
    $wire = [Text.Encoding]::ASCII.GetBytes($line+"X: a`r`n`r`n")
    $f = Start-LoopbackFixture -Reply $wire -FragmentDelayMs 2
    try {
        $r = Test-ProxyProtocol -Candidate $f.Candidate -TimeoutMilliseconds 3000
        Equal $r.Ok $true
        Equal $f.Requests.Count 1
    } finally { Stop-LoopbackFixture $f }
}
