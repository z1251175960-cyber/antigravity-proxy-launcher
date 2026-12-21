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
