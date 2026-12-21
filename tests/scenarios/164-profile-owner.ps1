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
