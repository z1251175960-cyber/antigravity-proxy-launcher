# Identify conflicting and ineffective profile options

function Assert-Warnings([string]$Json,[string[]]$Expected) {
    $path = Join-Path $temp 'warnings.json'
    [IO.File]::WriteAllText($path,$Json)
    $r = Get-LauncherConfigCheck -Path $path -Required
    Equal $r.valid $true
    Equal $r.warningCodes $Expected
    Check (($r | ConvertTo-Json -Depth 5) -notmatch 'private-fixture')
}

Scenario 'Flag repeated Chromium server assignments only once' {
    Assert-Warnings '{"ArgumentList":["--proxy-server=private-fixture","--proxy-server=private-fixture","--proxy-server=private-fixture"]}' @('multiple_server_switches')
}

Scenario 'Flag competing bypass assignments in raw arguments' {
    Assert-Warnings '{"Arguments":"--proxy-bypass-list=a --proxy-bypass-list=b"}' @('multiple_bypass_switches')
}

Scenario 'Warn when a direct mode switch can override Chromium settings' {
    Assert-Warnings '{"ArgumentList":["--no-proxy-server"]}' @('direct_mode_switch')
}

Scenario 'Report a competing PAC switch without returning its contents' {
    Assert-Warnings '{"Arguments":"--proxy-pac-url=private-fixture"}' @('pac_switch')
}

Scenario 'Detect an explicit proxy auto detection option ahead of the delimiter' {
    Assert-Warnings '{"ArgumentList":["--proxy-auto-detect","--","--no-proxy-server"]}' @('auto_detect_switch')
}

Scenario 'Identify an unused remote permission when automatic discovery is selected' {
    Assert-Warnings '{"AllowRemoteProxy":true}' @('remote_permission_unused')
}

Scenario 'Call out inactive file bypass rules when Chromium injection is disabled' {
    Assert-Warnings '{"UseChromiumProxy":false,"ChromiumBypassList":"private-fixture"}' @('inactive_bypass_list')
}

Scenario 'Report when an argv bypass replaces the file setting' {
    Assert-Warnings '{"ChromiumBypassList":"private-fixture","ArgumentList":["--proxy-bypass-list=localhost"]}' @('file_bypass_overridden')
}

Scenario 'Keep a stable list order for independent policy warnings' {
    Assert-Warnings '{"Proxy":"http://localhost:8080","AllowRemoteProxy":true,"Arguments":"--proxy-pac-url=x --NO-PROXY-SERVER --proxy-auto-detect"}' @('direct_mode_switch', 'pac_switch', 'auto_detect_switch', 'remote_permission_unused')
}

Scenario 'Treat lookalikes and text after the option terminator as data' {
    Assert-Warnings '{"ArgumentList":["--description=--proxy-pac-url","--no-proxy-servers","--","--proxy-auto-detect","--proxy-server=a","--proxy-server=b"]}' @()
}
