# Fix ambiguous and host-specific settings documents

$configFile = Join-Path $temp 'configuration.json'
function Load-Settings([string]$Text) {
    [IO.File]::WriteAllText($configFile, $Text)
    Read-LauncherConfig -Path $configFile -Required
}

Scenario 'Reject duplicate proxy fields instead of using the last value' {
    Reject { Load-Settings '{"Proxy":"Auto","Proxy":"private-fixture"}' } 'duplicate field'
    Equal (Load-Settings '{"Proxy":"Auto"}').Proxy 'Auto'
}

Scenario 'Reject a second remote permission regardless of key casing' {
    Reject { Load-Settings '{"AllowRemoteProxy":false,"allowremoteproxy":true}' } 'duplicate field'
    Equal (Load-Settings '{"allowremoteproxy":false}').AllowRemoteProxy $false
}

Scenario 'Compare escaped configuration names after decoding Unicode escapes' {
    Reject { Load-Settings '{"Proxy":"Auto","Pr\u006fxy":"private-fixture"}' } 'duplicate field'
    Equal (Load-Settings '{"Pr\u006fxy":"localhost:7891"}').Proxy 'localhost:7891'
}

Scenario 'Disallow a trailing comma after a configuration field' {
    Reject { Load-Settings '{"Arguments":"private-fixture",}' } 'malformed JSON'
    Equal (Load-Settings '{  }').SchemaVersion 1
}

Scenario 'Separate real JSON comments from comment-like text inside values' {
    Reject { Load-Settings '{/*private-fixture*/"SkipWindowCheck":true}' } 'malformed JSON'
    Equal (Load-Settings '{"Arguments":"/* data */"}').Arguments '/* data */'
}

Scenario 'Reject single-quoted object names without disclosing their contents' {
    Reject { Load-Settings "{'private-fixture':'a'}" } 'malformed JSON'
    Equal (Load-Settings '{"Arguments":"it''s data"}').Arguments "it's data"
}

Scenario 'Require one complete object and no trailing root value' {
    Reject { Load-Settings '{} {"Proxy":"private-fixture"}' } 'malformed JSON'
    Reject { Load-Settings '{"Proxy":"Auto"]' } 'malformed JSON'
    Equal (Load-Settings "`t{}`r`n").Proxy 'Auto'
}

Scenario 'Reject malformed and overflowing integers before binding timeouts' {
    foreach ($number in '00','1e2','+2','0.1','9223372036854775808') {
        Reject { Load-Settings ('{"StartupTimeoutSeconds":' + $number + '}') } 'malformed JSON'
    }
    Equal (Load-Settings '{"StartupTimeoutSeconds":300}').StartupTimeoutSeconds 300
}

Scenario 'Preserve argument strings that resemble dates, punctuation or object syntax' {
    $settings = Load-Settings '{"Arguments":"\/Date(0)\/, \"Proxy\":false}","AppPath":"","ProxyTimeoutMilliseconds":1200}'
    Equal $settings.Arguments '/Date(0)/, "Proxy":false}'
    Equal $settings.Proxy 'Auto'
    Equal $settings.ProxyTimeoutMilliseconds 1200
}

Scenario 'Expose duplicate settings as an actionable context before discovery' {
    [IO.File]::WriteAllText($configFile, '{"Proxy":"Auto","Proxy":"private-fixture"}')
    $m = Get-LauncherConfigMetadata $configFile
    Equal $m.errorContext 'duplicate_field'
    Equal $m.errorCode 'configuration_invalid'
    Check (-not $m.loaded -and $m.error -notmatch 'private-fixture')
}
