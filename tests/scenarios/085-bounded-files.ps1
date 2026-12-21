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

Scenario 'Remove a single UTF-8 byte-order mark but keep a second content marker' {
    Equal (Read-Bytes @(239,187,191,239,187,191,65)) ([string][char]0xfeff + 'A')
    Equal (Read-Bytes @(239,187,191)) ''
}

Scenario 'Accept marked little and big endian UTF-16 settings' {
    Equal (Read-Bytes @(255,254,65,0,66,0)) 'AB'
    Equal (Read-Bytes @(254,255,0,65,0,66)) 'AB'
}

Scenario 'Prefer a four-byte Unicode signature over its UTF-16 prefix' {
    Equal (Read-Bytes @(255,254,0,0,65,0,0,0)) 'A'
    Equal (Read-Bytes @(0,0,254,255,0,0,0,66)) 'B'
}

Scenario 'Reject incomplete UTF-8 and UTF-16 instead of inserting replacement characters' {
    Reject { Read-Bytes @(97,194) } 'invalid Unicode'
    Reject { Read-Bytes @(255,254,65) } 'invalid Unicode'
    Equal (Read-Bytes @(239,191,189)) ([string][char]0xfffd)
}

Scenario 'Distinguish zero bytes from a missing or unreadable settings file' {
    Equal (Read-Bytes @()) ''
    Reject { Read-LauncherConfig $file } 'configuration is empty'
}

Scenario 'Release a read handle after a decoder failure and allow an immediate rewrite' {
    Reject { Read-Bytes @(240,159) } 'invalid Unicode'
    [IO.File]::WriteAllText($file,'{"Proxy":"Auto"}')
    Equal (Read-LauncherConfig $file -Required).Proxy 'Auto'
}

Scenario 'Report an exclusive sharing conflict without exposing a local path' {
    [IO.File]::WriteAllText($file,'retry')
    $hold = [IO.File]::Open($file,'Open','ReadWrite','None')
    try { Reject { Read-BoundedTextFile -Path $file -RetryCount 1 -RetryDelayMilliseconds 1 } 'cannot read' }
    finally { $hold.Dispose() }
    Equal (Read-BoundedTextFile $file) 'retry'
}
