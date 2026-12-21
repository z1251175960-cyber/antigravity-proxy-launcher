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
