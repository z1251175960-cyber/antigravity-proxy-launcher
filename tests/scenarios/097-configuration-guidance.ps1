# Explain how to correct invalid profiles

$file = Join-Path $temp 'guide.json'
function Assert-Guide([string]$Expected,[string]$Phrase) {
    $r = Get-LauncherConfigCheck -Path $file -Required
    Equal $r.errorContext $Expected
    Check ($r.hint.Contains($Phrase))
    Check ($r.hint -notmatch 'private-fixture')
    Equal (Get-LauncherConfigCheck -Path '').hint $null
}

Scenario 'Recommend a real file rather than a folder or missing path' {
    $file = $temp
    Assert-Guide 'not_a_file' 'directory'
    Check ((Get-LauncherConfigurationHint 'missing_configuration') -ne (Get-LauncherConfigurationHint other))
}

Scenario 'Explain file access, encoding and size constraints separately' {
    [IO.File]::WriteAllBytes($file,[byte[]]@(0xc0,0x80))
    Assert-Guide 'invalid_encoding' 'UTF-8'
    Check ((Get-LauncherConfigurationHint 'read_failed') -ne (Get-LauncherConfigurationHint other))
    Check ((Get-LauncherConfigurationHint 'size_limit') -ne (Get-LauncherConfigurationHint other))
}

Scenario 'Show a minimal object example when the JSON root is wrong' {
    [IO.File]::WriteAllText($file,'[]')
    Assert-Guide 'expected_object' 'object'
    Check ((Get-LauncherConfigurationHint 'empty_configuration') -ne (Get-LauncherConfigurationHint other))
}

Scenario 'Describe the accepted JSON grammar after a syntax failure' {
    [IO.File]::WriteAllText($file,'{"Arguments":"private-fixture",}')
    Assert-Guide 'invalid_json' 'trailing commas'
}

Scenario 'Explain the difference between unknown keys and duplicate keys' {
    [IO.File]::WriteAllText($file,'{"Arguments":"private-fixture","arguments":""}')
    Assert-Guide 'duplicate_field' 'duplicate'
    Check ((Get-LauncherConfigurationHint 'unknown_field') -ne (Get-LauncherConfigurationHint other))
}

Scenario 'Identify the supported schema without copying a submitted value' {
    [IO.File]::WriteAllText($file,'{"SchemaVersion":33}')
    Assert-Guide 'schema_version' 'SchemaVersion 1'
    Check ((Get-LauncherConfigurationHint 'schema_type') -ne (Get-LauncherConfigurationHint other))
}

Scenario 'Guide callers toward a single argv representation' {
    [IO.File]::WriteAllText($file,'{"Arguments":"private-fixture","ArgumentList":[""]}')
    Assert-Guide 'argument_conflict' 'ArgumentList'
    Check ((Get-LauncherConfigurationHint 'field_type_or_range') -ne (Get-LauncherConfigurationHint other))
}

Scenario 'State the right timeout bounds and units without suggesting network retries' {
    [IO.File]::WriteAllText($file,'{"ProxyTimeoutMilliseconds":10}')
    Assert-Guide 'proxy_timeout_range' 'milliseconds'
    Check ((Get-LauncherConfigurationHint 'startup_timeout_range') -ne (Get-LauncherConfigurationHint other))
}

Scenario 'Distinguish endpoint syntax from a CONNECT target' {
    [IO.File]::WriteAllText($file,'{"ProxyProbeTarget":"https://private-fixture.test/"}')
    Assert-Guide 'probe_target' 'host:port'
    Check ((Get-LauncherConfigurationHint 'proxy_value') -ne (Get-LauncherConfigurationHint other))
}

Scenario 'Explain separator and character rules for a Chromium bypass list' {
    [IO.File]::WriteAllText($file,'{"ChromiumBypassList":"; ;"}')
    Assert-Guide 'bypass_list' 'semicolons'
}
