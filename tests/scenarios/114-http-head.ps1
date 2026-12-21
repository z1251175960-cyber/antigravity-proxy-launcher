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
