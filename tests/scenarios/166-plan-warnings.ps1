# Explain the effective launch settings after command-line overrides

$p = Join-Path $temp 'config.json'
$tool = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
function Review-Plan([string]$FileText, [hashtable]$Overrides=@{}) {
    [IO.File]::WriteAllText($p,$FileText)
    $outcome = & $tool -PlanOnly -AsJson -ConfigPath $p @Overrides
    Check ($outcome -notmatch 'private-fixture')
    $outcome | ConvertFrom-Json
}

Scenario 'Keep file-only and resolved warnings aligned when no override is supplied' {
    $r = Review-Plan '{"Arguments":"--no-proxy-server --proxy-auto-detect","AllowRemoteProxy":true}'
    $fileCheck = Get-LauncherConfigCheck $p
    Equal $r.warningCodes $fileCheck.warningCodes
    Equal @($r.warningDetails | ForEach-Object { $_.hint }) @($fileCheck.warningDetails | ForEach-Object { $_.hint })
    Equal $r.configSource 'file'
}

Scenario 'Remove an obsolete PAC warning when the user clears raw profile arguments' {
    $r = Review-Plan '{"Arguments":"--proxy-pac-url=private-fixture"}' @{Arguments=''}
    Equal $r.warningCodes @()
    Equal $r.argumentSource 'command_line'
}

Scenario 'Warn on a command-line PAC option even when the profile did not contain it' {
    $r = Review-Plan '{}' @{ArgumentsJson='["--proxy-pac-url=private-fixture"]'}
    Equal $r.warningCodes @('pac_switch')
    Check ($r.warningDetails[0].hint -match 'proxy-pac-url')
}

Scenario 'Suppress a profile wildcard warning when the CLI provides a narrow replacement' {
    $r = Review-Plan '{"AdditionalNoProxy":"*"}' @{AdditionalNoProxy='private-fixture.test'}
    Equal $r.warningCodes @()
    Equal $r.additionalNoProxyCount 1
}

Scenario 'Warn when the CLI disables the file Chromium list' {
    $r = Review-Plan '{"ChromiumBypassList":"private-fixture"}' @{NoChromiumProxy=$true}
    Equal $r.warningCodes @('inactive_bypass_list')
}

Scenario 'Detect a file rule displaced by an explicit argument before the terminator' {
    $r = Review-Plan '{"ChromiumBypassList":"localhost"}' @{ArgumentsJson='["--proxy-bypass-list=private-fixture","--"]'}
    Equal $r.warningCodes @('file_bypass_overridden')
    Equal $r.arguments.injectBypass $false
}

Scenario 'Do not flag a disabled file list when it was replaced on the command line' {
    $r = Review-Plan '{"ChromiumBypassList":"unused.test"}' @{ChromiumBypassList='working.test';NoChromiumProxy=$true}
    Equal $r.warningCodes @()
}

Scenario 'Re-evaluate remote permission when an explicit endpoint replaces auto selection' {
    $r = Review-Plan '{"AllowRemoteProxy":true}' @{Proxy='private-fixture.test:7890'}
    Equal $r.warningCodes @()
    Equal $r.proxySelection 'explicit'
}

Scenario 'Keep empty hints in JSON when configuration loading is disabled' {
    $r = & $tool -PlanOnly -AsJson -NoConfig | ConvertFrom-Json
    Equal $r.configSource 'disabled'
    Equal $r.warningDetails @()
}

Scenario 'Report combined effective warnings in deterministic order after tokenization' {
    $r = Review-Plan '{"AllowRemoteProxy":true}' @{Arguments='--proxy-server=a --proxy-server=b --no-proxy-server';AdditionalNoProxy='*'}
    Equal $r.warningCodes @('multiple_server_switches','direct_mode_switch','remote_permission_unused','additional_bypass_all')
    Equal $r.warningDetails.Count 4
}
