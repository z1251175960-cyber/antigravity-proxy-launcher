# Apply the same owner-path requirement in profiles and runtime checks

$p = Join-Path $temp 'owner.json'
$launch = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$tool = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
function Owner-Profile([string]$Text) {
    [IO.File]::WriteAllText($p,$Text)
    Get-LauncherConfigCheck -Path $p -Required
}

Scenario 'Keep path evidence optional by default for compatibility' {
    Equal (Owner-Profile '{}').requireOwnerPath $false
    Equal (Read-LauncherConfig '').RequireOwnerPath $false
}

Scenario 'Require a JSON boolean for the ownership policy' {
    foreach ($v in '1','null','"true"') {
        $r = Owner-Profile ('{"RequireOwnerPath":'+$v+'}')
        Equal $r.valid $false
        Equal $r.errorCode 'configuration_invalid'
    }
}

Scenario 'Recognize an unused remote permission without weakening automatic owner checks' {
    $r = Owner-Profile '{"RequireOwnerPath":true,"AllowRemoteProxy":true}'
    Equal $r.valid $true
    Equal $r.requireOwnerPath $true
    Equal $r.warningCodes @('remote_permission_unused')
}

Scenario 'Identify explicit mode conflicts with a stable code, hint and context' {
    $r = Owner-Profile '{"Proxy":"127.0.0.1:8123","RequireOwnerPath":true,"AllowRemoteProxy":true}'
    Equal $r.valid $false
    Equal $r.errorCode 'owner_policy_conflict'
    Equal $r.errorContext 'owner_policy'
    Check ($r.hint -match 'AllowRemoteProxy')
}

Scenario 'Preserve file owner requirements in the offline plan unless explicitly overridden' {
    $null = Owner-Profile '{"RequireOwnerPath":true}'
    Equal (& $launch -PlanOnly -ConfigPath $p -AsJson | ConvertFrom-Json).requireOwnerPath $true
    Equal (& $launch -PlanOnly -ConfigPath $p -RequireOwnerPath:$false -AsJson | ConvertFrom-Json).requireOwnerPath $false
}

Scenario 'Allow removal of a conflicting remote permission before enforcing effective settings' {
    $null = Owner-Profile '{"Proxy":"127.0.0.1:8123","RequireOwnerPath":true,"AllowRemoteProxy":true}'
    $r = & $launch -PlanOnly -ConfigPath $p -AllowRemoteProxy:$false -AsJson | ConvertFrom-Json
    Equal $r.requireOwnerPath $true
    Equal $r.proxySelection 'explicit'
}

Scenario 'Make an inconsistent comparison profile invalid rather than merely different' {
    $null = Owner-Profile '{"Proxy":"127.0.0.1:8123","RequireOwnerPath":true,"AllowRemoteProxy":true}'
    $r = Compare-LauncherConfigProfiles -ComparePath $p
    Equal $r.valid $false
    Equal $r.errorSide 'comparison'
    Equal $r.errorContext 'owner_policy'
}

Scenario 'Do not issue a loopback request when ownership and validation mode conflict' {
    $null = Owner-Profile '{"RequireOwnerPath":true}'
    $server = Start-LoopbackFixture
    try {
        $r = & $tool -ConfigPath $p -Proxy $server.Candidate.Uri.AbsoluteUri -SkipAppCheck -AllowRemoteProxy -AsJson | ConvertFrom-Json
        Equal $r.requireOwnerPath $true
        Equal $r.proxyErrorCode 'owner_policy_conflict'
        Equal $server.Requests.Count 0
    } finally { Stop-LoopbackFixture $server }
}

Scenario 'Keep the local owner requirement when a proxy is explicitly selected on the CLI' {
    $null = Owner-Profile '{"RequireOwnerPath":true}'
    $r = & $launch -PlanOnly -ConfigPath $p -Proxy '127.0.0.1:8090' -AsJson | ConvertFrom-Json
    Equal $r.requireOwnerPath $true
    Equal $r.proxyTransportScheme 'http'
}

Scenario 'Classify an ownership policy change separately from a proxy URL change' {
    $null = Owner-Profile '{"RequireOwnerPath":true,"Proxy":"Auto"}'
    Equal (Compare-LauncherConfigProfiles -ComparePath $p).changedFields @('RequireOwnerPath')
}
