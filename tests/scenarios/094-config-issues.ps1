# Classify file, parsing and field problems in offline status

$path = Join-Path $temp 'private-fixture.json'
function Assert-ConfigIssue([string]$Context) {
    $r = Get-LauncherConfigCheck -Path $path -Required
    Equal $r.errorContext $Context
    Equal $r.errorCode 'configuration_invalid'
    Equal $r.valid $false
    Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
}

Scenario 'Identify a directory supplied instead of a JSON profile' {
    $path = $temp
    Assert-ConfigIssue 'not_a_file'
}

Scenario 'Distinguish a top-level array from malformed JSON' {
    [IO.File]::WriteAllText($path,'[{"Arguments":"private-fixture"}]')
    Assert-ConfigIssue 'expected_object'
}

Scenario 'Separate incomplete JSON from filesystem errors' {
    [IO.File]::WriteAllText($path,'{"AppPath":"private-fixture"')
    Assert-ConfigIssue 'invalid_json'
}

Scenario 'Detect a damaged Unicode input before JSON tokenization' {
    [IO.File]::WriteAllBytes($path,[byte[]]@(0xff,0xfe,0x7b))
    Assert-ConfigIssue 'invalid_encoding'
}

Scenario 'Call out the one MiB file size ceiling separately' {
    [IO.File]::WriteAllBytes($path,[byte[]]::new(1048577))
    Assert-ConfigIssue 'size_limit'
}

Scenario 'Classify sharing errors without disclosing a filesystem path' {
    [IO.File]::WriteAllText($path,'{}')
    function Read-BoundedTextFile([string]$Path,[int]$MaxBytes,[int]$RetryCount) { if ($Path -eq $pathUnderTest) { throw 'private-fixture sharing violation' }; [IO.File]::ReadAllText($Path) }
    $pathUnderTest = $path
    Assert-ConfigIssue 'read_failed'
}

Scenario 'Separate competing raw and array arguments from field type errors' {
    [IO.File]::WriteAllText($path,'{"Arguments":"private-fixture","ArgumentList":[]}')
    Assert-ConfigIssue 'argument_conflict'
}

Scenario 'Point to the startup window when the seconds bound is violated' {
    [IO.File]::WriteAllText($path,'{"StartupTimeoutSeconds":301}')
    Assert-ConfigIssue 'startup_timeout_range'
}

Scenario 'Distinguish a proxy probe range error from a network timeout' {
    [IO.File]::WriteAllText($path,'{"ProxyTimeoutMilliseconds":99}')
    Assert-ConfigIssue 'proxy_timeout_range'
}

Scenario 'Differentiate an invalid schema type from a newer schema revision' {
    [IO.File]::WriteAllText($path,'{"SchemaVersion":"private-fixture"}')
    Assert-ConfigIssue 'schema_type'
}
