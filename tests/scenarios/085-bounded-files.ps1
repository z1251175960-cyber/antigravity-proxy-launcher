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
