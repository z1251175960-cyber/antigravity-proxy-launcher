# Catch impossible command sizes during offline checks and give safe next steps

$tool = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
function Check-Rendered([hashtable]$ProfileSettings) {
    $path = Join-Path $temp 'private-fixture.json'
    [IO.File]::WriteAllText($path,($ProfileSettings | ConvertTo-Json -Depth 4 -Compress))
    $r = Get-LauncherConfigCheck $path -Required
    Check (($r | ConvertTo-Json -Depth 5) -notmatch 'private-fixture')
    $r
}
function Failed-Plan([hashtable]$Settings) {
    $raw = & $tool -NoConfig -PlanOnly -AsJson @Settings
    $r = $raw | ConvertFrom-Json
    Equal $r.resultType 'error'
    Check ($raw -notmatch 'private-fixture' -and $r.hint.Length -gt 10)
    $r
}

Scenario 'Reject a raw argument tail that cannot possibly fit before attempting an application lookup' {
    $r = Check-Rendered @{Arguments=('private-fixture'+('a'*32768))}
    Equal $r.valid $false
    Equal $r.errorContext 'command_limit'
    Check ($r.hint -match '32767')
    Equal $r.arguments $null
}

Scenario 'Account for spaces and quotes added to list arguments in a profile check' {
    $r = Check-Rendered @{ArgumentList=@(('a '*16381+' \'));UseChromiumProxy=$false}
    Equal $r.valid $false
    Equal $r.errorCode 'arguments_invalid'
    Equal $r.commandUnits $null
}

Scenario 'Include the configured executable and auto-injected Chromium flags in offline size checks' {
    $raw = 'x'*32720
    $r = Check-Rendered @{Arguments=$raw; AppPath='C:\Antigravity.exe';Proxy='localhost:8080'}
    Equal $r.errorContext 'command_limit'
    $r = Check-Rendered @{Arguments=$raw; AppPath='C:\Antigravity.exe';Proxy='localhost:8080';UseChromiumProxy=$false}
    Equal $r.valid $true
    Equal $r.commandUnits (Get-LauncherCommandLength 'C:\Antigravity.exe' $raw)
}

Scenario 'Do not conflate an empty argument list with a missing one in the offline renderer' {
    $r = Check-Rendered @{ArgumentList=@()}
    Equal $r.arguments.mode 'list'
    Equal $r.arguments.count 0
    Equal $r.commandUnits $null
    Check ($r.commandUnitsLowerBound -gt 0)
}

Scenario 'Return the same configured size from both profile and launch previews' {
    $argsFile = @{ArgumentList=@('','two words','private-fixture');AppPath='D:\private-fixture\Antigravity.exe';Proxy='127.0.0.1:3219'}
    $r = Check-Rendered $argsFile
    $preview = & $tool -PlanOnly -ConfigPath (Join-Path $temp 'private-fixture.json') -AsJson | ConvertFrom-Json
    Equal $r.commandUnits $preview.commandUnits
    Equal $r.commandUnitsLowerBound $preview.commandUnitsLowerBound
    Equal $r.arguments.count 3
}

Scenario 'Explain a bad executable shape without showing the supplied name' {
    $r = Failed-Plan @{AppPath='private-fixture.exe'}
    Equal $r.errorContext 'app_path'
    Check ($r.hint -match 'Antigravity\.exe')
}

Scenario 'Differentiate argument conflicts from malformed JSON list input' {
    Equal (Failed-Plan @{Arguments='private-fixture';ArgumentsJson='[]'}).errorContext 'argument_conflict'
    Equal (Failed-Plan @{ArgumentsJson='[private-fixture]'}).errorContext 'argument_input'
}

Scenario 'Keep individual timeout hints tied to the correct units' {
    Equal (Failed-Plan @{StartupTimeoutSeconds=0}).errorContext 'startup_timeout_range'
    Equal (Failed-Plan @{ProxyTimeoutMilliseconds=42}).errorContext 'proxy_timeout_range'
}

Scenario 'Tell the user which check is offline for incompatible switches' {
    $r = Failed-Plan @{ValidateOnly=$true}
    Equal $r.errorContext 'plan_mode'
    Check ($r.hint -match 'offline')
}

Scenario 'Provide recovery instructions for both owner conflicts and malformed proxy addresses' {
    Equal (Failed-Plan @{Proxy='localhost:8080';AllowRemoteProxy=$true;RequireOwnerPath=$true}).errorContext 'owner_policy'
    Equal (Failed-Plan @{Proxy='private-fixture'}).errorContext 'proxy_value'
}
