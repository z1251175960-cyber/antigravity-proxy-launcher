# Preview the launch command without looking up an app or opening a connection

$runPlan = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$profileFile = Join-Path $temp 'private-fixture.json'
[IO.File]::WriteAllText($profileFile,'{"ArgumentList":["private-fixture",""],"AdditionalNoProxy":"private-fixture.test","SkipWindowCheck":true}')
function Plan([hashtable]$Settings) {
    if (-not $Settings.ContainsKey('ConfigPath')) { $Settings.NoConfig = $true }
    $raw = & $runPlan -PlanOnly -AsJson @Settings
    Check ($raw -notmatch 'private-fixture|127\.0\.0\.1|:54321')
    $raw | ConvertFrom-Json
}

Scenario 'Return a distinct plan without invoking process, registry or network commands' {
    function Get-Process { throw 'unexpected process query' }
    function Get-ItemProperty { throw 'unexpected registry query' }
    function Get-NetTCPConnection { throw 'unexpected listener query' }
    $r = Plan @{}
    Equal $r.resultType 'launch_plan'
    Equal $r.networkChecked $false
    Equal $r.appChecked $false
    Equal $r.commandUnits $null
    Check (-not $r.PSObject.Properties['healthy'])
}

Scenario 'Calculate configured command size even if the application and port do not exist' {
    $app = 'Z:\private-fixture\Antigravity.exe'
    $r = Plan @{AppPath=$app;Proxy='127.0.0.1:54321';Arguments='private-fixture'}
    $p = New-LauncherCommandPlan -AppPath $app -ProxyUrl 'http://127.0.0.1:54321' -Arguments 'private-fixture' -UseChromiumProxy
    Equal $r.commandUnits $p.minimumUnits
    Equal $r.proxyTransportScheme 'http'
    Equal $r.discoverySource $null
    Equal $r.argumentSource 'command_line'
}

Scenario 'Keep auto discovery limits visible without guessing the eventual proxy length' {
    $r = Plan @{AppPath='D:\Antigravity.exe';DiscoverySource='Environment';DiscoveryMaxCandidates=7;DiscoveryBudgetMilliseconds=1100}
    Equal $r.commandUnits $null
    Check ($r.commandUnitsLowerBound -gt 0)
    Equal $r.discoveryMaxCandidates 7
    Equal $r.discoveryBudgetMilliseconds 1100
    Equal $r.discoverySource 'Environment'
}

Scenario 'Preview inherited list arguments and application settings without exposing values' {
    $r = Plan @{ConfigPath=$profileFile}
    Equal $r.argumentSource 'file'
    Equal $r.arguments.mode 'list'
    Equal $r.arguments.count 2
    Equal $r.additionalNoProxyCount 1
    Equal $r.skipWindowCheck $true
}

Scenario 'Preserve deliberately empty command-line lists over nonempty profile arguments' {
    $r = Plan @{ConfigPath=$profileFile;ArgumentsJson='[]';SkipWindowCheck=$false}
    Equal $r.argumentSource 'command_line'
    Equal $r.arguments.mode 'list'
    Equal $r.arguments.count 0
    Equal $r.skipWindowCheck $false
}

Scenario 'Calculate a full length when Chromium injection is disabled for auto selection' {
    $app = 'D:\Antigravity.exe'
    $r = Plan @{AppPath=$app;NoChromiumProxy=$true}
    Equal $r.commandUnits ($app.Length + 3)
    Equal $r.chromiumProxyEnabled $false
    Equal $r.arguments.injectServer $false
}

Scenario 'Reject an invalid executable shape without revealing its path' {
    $r = Plan @{AppPath='private-fixture.txt'}
    Equal $r.resultType 'error'
    Equal $r.errorCode 'app_path_invalid'
}

Scenario 'Validate remote policy without opening any proxy connection' {
    Equal (Plan @{Proxy='private-fixture.test:54321'}).errorCode 'proxy_url_invalid'
    $r = Plan @{Proxy='private-fixture.test:54321';AllowRemoteProxy=$true}
    Equal $r.networkChecked $false
    Equal $r.proxySelection 'explicit'
}

Scenario 'Reject incompatible owner and protocol-only policies during preview' {
    $r = Plan @{Proxy='127.0.0.1:54321';AllowRemoteProxy=$true;RequireOwnerPath=$true}
    Equal $r.errorCode 'owner_policy_conflict'
    Equal $r.message 'Cannot build the offline launch plan.'
}

Scenario 'Reject conflicting preview and validation modes before any runtime checks' {
    $r = Plan @{ValidateOnly=$true}
    Equal $r.resultType 'error'
    Equal $r.errorCode 'mode_conflict'
    Equal (Plan @{Arguments=('x'*32768)}).errorCode 'arguments_invalid'
}
