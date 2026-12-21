# Persist NO_PROXY source selection in a profile

$file = Join-Path $temp 'policy.json'
$startTool = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$statusTool = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
function Select-Rules([string]$Text) {
    [IO.File]::WriteAllText($file,$Text)
    Get-LauncherConfigCheck -Path $file -Required
}

Scenario 'Preserve the default for old profiles and built-in settings' {
    Equal (Read-LauncherConfig '').NoProxySource 'All'
    Equal (Select-Rules '{}').noProxySource 'All'
}
