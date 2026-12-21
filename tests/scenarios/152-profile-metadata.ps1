# Fix metadata for hidden and vanishing configuration files

$p = Join-Path $temp 'settings [x].json'
function Profile-Info([string]$Text) {
    $f = Join-Path $temp ([guid]::NewGuid().ToString('N') + '.json')
    [IO.File]::WriteAllText($f,$Text)
    Get-LauncherConfigMetadata $f
}

Scenario 'Read hidden configuration metadata by literal path and preserve byte size' {
    [IO.File]::WriteAllText($p,'{}')
    [IO.File]::SetAttributes($p,'Hidden')
    $m = Get-LauncherConfigMetadata $p
    Equal $m.exists $true
    Equal $m.loaded $true
    Equal $m.bytes 2
    Check ($m.lastWriteTimeUtc -match 'Z$')
}

Scenario 'Keep the distinction between absent optional settings and a loaded empty profile' {
    $m = Get-LauncherConfigMetadata (Join-Path $temp 'missing.json')
    Equal $m.exists $false
    Equal $m.loaded $false
    Equal $m.suppliedFields @()
    Equal $m.errorCode $null
    Equal (Profile-Info '{}').loaded $true
}

Scenario 'Classify an existing directory as a configuration error rather than an absent file' {
    $m = Get-LauncherConfigMetadata $temp
    Equal $m.exists $true
    Equal $m.bytes $null
    Equal $m.errorContext 'not_a_file'
    Equal $m.loaded $false
}

Scenario 'Prove observed files are still required when the reader runs' {
    $f = Join-Path $temp 'vanished.json'
    [IO.File]::WriteAllText($f,'{}')
    function Read-LauncherConfig([string]$Path,[switch]$Required,[switch]$AsSnapshot) {
        if ($Required -and $AsSnapshot) { throw 'Launcher configuration not found.' }
        throw 'incorrect optional fallback'
    }
    $m = Get-LauncherConfigMetadata $f
    Equal $m.exists $true
    Equal $m.loaded $false
    Equal $m.errorContext 'missing_configuration'
}

Scenario 'List only supplied fields in canonical rather than JSON property order' {
    $r = Profile-Info '{"UseChromiumProxy":false,"pROxy":"Auto","schemaversion":1}'
    Equal $r.suppliedFields @('SchemaVersion','Proxy','UseChromiumProxy')
    Equal $r.useChromiumProxy $false
}

Scenario 'Expose timeout values without conflating the seconds and milliseconds defaults' {
    $r = Profile-Info '{"ProxyTimeoutMilliseconds":900}'
    Equal $r.startupTimeoutSeconds 20
    Equal $r.proxyTimeoutMilliseconds 900
    Equal (Profile-Info '{"StartupTimeoutSeconds":99}').startupTimeoutSeconds 99
}

Scenario 'Do not echo the configured application path or raw arguments' {
    $m = Profile-Info '{"AppPath":"private-fixture","Arguments":"--profile=private-fixture"}'
    Equal $m.appPathConfigured $true
    Equal $m.argumentCount 1
    Check (($m | ConvertTo-Json) -notmatch 'private-fixture')
}

Scenario 'Count only distinct normalized bypass entries without revealing their names' {
    $m = Profile-Info '{"AdditionalNoProxy":"private-fixture.test,private-fixture.test;other.test"}'
    Equal $m.additionalNoProxyCount 2
    Check (($m | ConvertTo-Json) -notmatch 'private-fixture')
}

Scenario 'Withhold supplied fields and timeout values on an invalid schema' {
    $m = Profile-Info '{"SchemaVersion":2,"StartupTimeoutSeconds":33}'
    Equal $m.loaded $false
    Equal $m.errorContext 'schema_version'
    Equal $m.suppliedFields @()
    Equal $m.startupTimeoutSeconds $null
}

Scenario 'Do not leak a previous call into an empty-path result' {
    $prior = Profile-Info '{"ArgumentList":["x"]}'
    Equal $prior.argumentCount 1
    $m = Get-LauncherConfigMetadata
    Equal $m.argumentCount $null
    Equal $m.appPathConfigured $null
    Equal $m.additionalNoProxyCount $null
    Equal $m.path $null
}
