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
