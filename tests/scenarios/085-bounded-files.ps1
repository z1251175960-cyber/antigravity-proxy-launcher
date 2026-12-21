# Fix size checks and decoding on the same opened file

$file = Join-Path $temp 'private-fixture [0].json'
function Read-Bytes([byte[]]$Data) {
    [IO.File]::WriteAllBytes($file, $Data)
    Read-BoundedTextFile $file -MaxBytes 1024 -RetryCount 0
}

Scenario 'Accept exactly the byte limit without a wildcard path expansion' {
    $s = 'x' * 1024
    Equal (Read-Bytes ([Text.Encoding]::ASCII.GetBytes($s))) $s
    Check ([IO.File]::Exists($file))
}

Scenario 'Reject oversized input without copying its path into the error' {
    Reject { Read-Bytes ([byte[]]::new(1025)) } '1024-byte safety limit'
}

Scenario 'Count UTF-8 bytes rather than decoded characters at the safety boundary' {
    $pair = [string][char]0x3a9
    Equal (Read-Bytes ([Text.Encoding]::UTF8.GetBytes($pair * 512))) ($pair * 512)
    Reject { Read-Bytes ([Text.Encoding]::UTF8.GetBytes($pair * 513)) } 'safety limit'
}
